


SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;


CREATE EXTENSION IF NOT EXISTS "pg_cron" WITH SCHEMA "pg_catalog";






COMMENT ON SCHEMA "public" IS 'standard public schema';



CREATE EXTENSION IF NOT EXISTS "pg_stat_statements" WITH SCHEMA "extensions";






CREATE EXTENSION IF NOT EXISTS "pgcrypto" WITH SCHEMA "extensions";






CREATE EXTENSION IF NOT EXISTS "supabase_vault" WITH SCHEMA "vault";






CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA "extensions";






CREATE OR REPLACE FUNCTION "public"."cleanup_security"() RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
begin
  delete from public.webauthn_challenges where expires_at < now();
  delete from public.tg_dedupe           where created_at < now() - interval '1 day';
  delete from public.login_events        where created_at < now() - interval '90 days';
  delete from public.trusted_devices     where last_used  < now() - interval '30 days';
  delete from public.trash               where restored <> '' and restored < to_char((now() - interval '30 days') at time zone 'Asia/Ho_Chi_Minh', 'YYYY-MM-DD HH24:MI:SS');
end $$;


ALTER FUNCTION "public"."cleanup_security"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."rls_auto_enable"() RETURNS "event_trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'pg_catalog'
    AS $$
DECLARE
  cmd record;
  tbl name;
BEGIN
  FOR cmd IN
    SELECT *
    FROM pg_event_trigger_ddl_commands()
    WHERE command_tag IN ('CREATE TABLE', 'CREATE TABLE AS', 'SELECT INTO')
      AND object_type IN ('table','partitioned table')
  LOOP
     IF cmd.schema_name IS NOT NULL AND cmd.schema_name IN ('public') AND cmd.schema_name NOT IN ('pg_catalog','information_schema') AND cmd.schema_name NOT LIKE 'pg_toast%' AND cmd.schema_name NOT LIKE 'pg_temp%' THEN
      BEGIN
        SELECT c.relname INTO tbl FROM pg_catalog.pg_class c WHERE c.oid = cmd.objid;
        EXECUTE format('alter table if exists %I.%I enable row level security', cmd.schema_name, tbl);
        RAISE LOG 'rls_auto_enable: enabled RLS on %', cmd.object_identity;
      EXCEPTION
        WHEN OTHERS THEN
          RAISE LOG 'rls_auto_enable: failed to enable RLS on %', cmd.object_identity;
      END;
     ELSE
        RAISE LOG 'rls_auto_enable: skip % (either system schema or not in enforced list: %.)', cmd.object_identity, cmd.schema_name;
     END IF;
  END LOOP;
END;
$$;


ALTER FUNCTION "public"."rls_auto_enable"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."stc_acc_del"("p_uid" "uuid", "p_name" "text") RETURNS "void"
    LANGUAGE "plpgsql"
    AS $$
declare i public.accounts%rowtype;
begin
  if exists (select 1 from public.transactions where user_id = p_uid and (acc = p_name or acc_to = p_name)) then
    raise exception 'Tài khoản đang có giao dịch, không thể xóa';
  end if;
  select * into i from public.accounts where user_id = p_uid and name = p_name;
  if not found then return; end if;
  insert into public.trash (user_id, at, k, id, type, amount, acc) values (p_uid, public.stc_stamp(p_uid), 'tk', i.name, i.type, i.open_bal, case when i.skip then '1' else '' end);
  delete from public.accounts where user_id = p_uid and name = p_name;
end $$;


ALTER FUNCTION "public"."stc_acc_del"("p_uid" "uuid", "p_name" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."stc_acc_save"("p_uid" "uuid", "a" "jsonb", "p_old" "text") RETURNS "void"
    LANGUAGE "plpgsql"
    AS $$
declare
  v_name text := btrim(coalesce(a->>'name', '')); v_type text := btrim(coalesce(a->>'type', ''));
  v_open bigint; v_has_skip boolean := a ? 'skip' and jsonb_typeof(a->'skip') <> 'null';
  v_skip boolean := coalesce((a->>'skip') in ('true', '1', 't'), false);
  v_old text := nullif(btrim(coalesce(p_old, '')), '');
  i public.accounts%rowtype; d public.accounts%rowtype; v_found_i boolean; v_found_d boolean;
begin
  if v_name = '' then raise exception 'Thiếu tên tài khoản'; end if;
  if v_type <> '' and v_type not in ('Tiền mặt','Ngân hàng','Thẻ tín dụng','Ví điện tử','Tiết kiệm','Giữ Hộ') then
    raise exception 'Loại tài khoản phải là: Tiền mặt, Ngân hàng, Thẻ tín dụng, Ví điện tử, Tiết kiệm, Giữ Hộ';
  end if;
  if a->'open' is null or jsonb_typeof(a->'open') = 'null' or btrim(a->>'open') = '' then v_open := 0;
  else v_open := public.stc_int(a->'open'); if v_open is null then raise exception 'Số dư ban đầu phải là số nguyên'; end if; end if;

  select * into i from public.accounts where user_id = p_uid and name = coalesce(v_old, v_name); v_found_i := found;
  select * into d from public.accounts where user_id = p_uid and name = v_name;                  v_found_d := found;

  if v_old is null and v_found_i then
    if i.type = v_type and i.open_bal = v_open and (not v_has_skip or v_skip = i.skip) then return; end if;   -- gửi lại cùng nội dung: bỏ qua
    raise exception 'Tài khoản "%" đã tồn tại', v_name;
  end if;
  if v_old is not null and not v_found_i then
    if v_found_d and d.type = v_type and d.open_bal = v_open and (not v_has_skip or v_skip = d.skip) then return; end if;
    raise exception 'Không tìm thấy tài khoản "%"', v_old;
  end if;
  if v_old is not null and v_name <> v_old and v_found_d then raise exception 'Tên "%" đã được dùng', v_name; end if;

  if not v_found_i then
    if (select count(*) from public.accounts where user_id = p_uid) >= 20 then raise exception 'Đã đủ 20 tài khoản (giới hạn của bảng)'; end if;
    insert into public.accounts (user_id, name, type, open_bal, skip) values (p_uid, v_name, v_type, v_open, v_skip);
  else
    update public.accounts set name = v_name, type = v_type, open_bal = v_open, skip = case when v_has_skip then v_skip else skip end
     where user_id = p_uid and name = i.name;
    if v_name <> i.name then
      update public.transactions set acc = v_name where user_id = p_uid and acc = i.name;
      update public.transactions set acc_to = v_name where user_id = p_uid and acc_to = i.name;
    end if;
  end if;
end $$;


ALTER FUNCTION "public"."stc_acc_save"("p_uid" "uuid", "a" "jsonb", "p_old" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."stc_auth_state"("p_uid" "uuid") RETURNS "jsonb"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public', 'auth'
    AS $$
  select jsonb_build_object(
    'v', coalesce((select revoked_at from public.profiles where user_id = p_uid), 0),
    'd', coalesce((select jsonb_agg(id) from public.trusted_devices where user_id = p_uid), '[]'::jsonb),
    'u', exists (select 1 from auth.users where id = p_uid and deleted_at is null and (banned_until is null or banned_until < now())));   -- tài khoản còn tồn tại và không bị khóa
$$;


ALTER FUNCTION "public"."stc_auth_state"("p_uid" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."stc_cat_del"("p_uid" "uuid", "p_c" "jsonb") RETURNS "void"
    LANGUAGE "plpgsql"
    AS $$
declare v_t text := btrim(coalesce(p_c->>'t','')); v_p text := btrim(coalesce(p_c->>'p','')); v_c text := btrim(coalesce(p_c->>'c',''));
begin
  if exists (select 1 from public.transactions where user_id = p_uid and type = v_t and cat = v_p and sub = v_c) then
    raise exception 'Hạng mục đang có giao dịch, không thể xóa';
  end if;
  if not exists (select 1 from public.categories where user_id = p_uid and t = v_t and p = v_p and c = v_c) then return; end if;
  insert into public.trash (user_id, at, k, type, cat, sub) values (p_uid, public.stc_stamp(p_uid), 'dm', v_t, v_p, v_c);
  delete from public.categories where user_id = p_uid and t = v_t and p = v_p and c = v_c;
end $$;


ALTER FUNCTION "public"."stc_cat_del"("p_uid" "uuid", "p_c" "jsonb") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."stc_cat_save"("p_uid" "uuid", "p_c" "jsonb", "p_o" "jsonb") RETURNS "void"
    LANGUAGE "plpgsql"
    AS $$
declare
  v_t text := btrim(coalesce(p_c->>'t', '')); v_p text := btrim(coalesce(p_c->>'p', '')); v_n text := btrim(coalesce(p_c->>'c', ''));
  has_old boolean := p_o is not null and jsonb_typeof(p_o) = 'object';
  ot text; op text; oc text; i public.categories%rowtype; v_found boolean := false;
begin
  if v_t not in ('Chi', 'Thu') then raise exception 'Loại phải là Chi hoặc Thu'; end if;
  if v_p = '' or v_n = '' then raise exception 'Thiếu hạng mục cha hoặc hạng mục con'; end if;
  if has_old then
    ot := btrim(coalesce(p_o->>'t', '')); op := btrim(coalesce(p_o->>'p', '')); oc := btrim(coalesce(p_o->>'c', ''));
    select * into i from public.categories where user_id = p_uid and t = ot and c = oc and p = op; v_found := found;
  end if;
  if not has_old and exists (select 1 from public.categories where user_id = p_uid and t = v_t and p = v_p and c = v_n) then return; end if;
  if has_old and not v_found then
    if exists (select 1 from public.categories where user_id = p_uid and t = v_t and p = v_p and c = v_n) then return; end if;
    raise exception 'Không tìm thấy hạng mục cần sửa';
  end if;
  if exists (select 1 from public.categories where user_id = p_uid and t = v_t and c = v_n and not (v_found and t = i.t and c = i.c)) then
    raise exception 'Đã có hạng mục con "%" (mỗi hạng mục con phải có tên riêng)', v_n;
  end if;
  if has_old and ot <> v_t and exists (select 1 from public.transactions where user_id = p_uid and type = ot and cat = op and sub = oc) then
    raise exception 'Hạng mục đang có giao dịch, không đổi loại Chi/Thu được';
  end if;
  if not v_found then
    if (select count(*) from public.categories where user_id = p_uid) >= 100 then raise exception 'Đã đủ 100 hạng mục (giới hạn của bảng)'; end if;
    insert into public.categories (user_id, t, p, c) values (p_uid, v_t, v_p, v_n);
  else
    update public.categories set t = v_t, p = v_p, c = v_n where user_id = p_uid and t = i.t and c = i.c;
    if op <> v_p or oc <> v_n then
      update public.transactions set cat = v_p, sub = v_n where user_id = p_uid and type = ot and cat = op and sub = oc;
      if op <> v_p and not exists (select 1 from public.categories where user_id = p_uid and t = 'Chi' and p = op) then
        delete from public.limits l where l.user_id = p_uid and l.cat = op
          and exists (select 1 from public.limits m where m.user_id = p_uid and m.per = l.per and m.cat = v_p);
        update public.limits set cat = v_p where user_id = p_uid and cat = op;
      end if;
    end if;
  end if;
end $$;


ALTER FUNCTION "public"."stc_cat_save"("p_uid" "uuid", "p_c" "jsonb", "p_o" "jsonb") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."stc_int"("j" "jsonb") RETURNS bigint
    LANGUAGE "plpgsql" IMMUTABLE
    AS $_$
declare s text; n numeric;
begin
  if j is null or jsonb_typeof(j) = 'null' then return null; end if;
  if jsonb_typeof(j) = 'number' then n := (j #>> '{}')::numeric;
  else
    s := regexp_replace(btrim(j #>> '{}'), '[₫đĐ\s]', '', 'g');
    if s ~ '^-?\d{1,3}(\.\d{3})+$' then s := replace(s, '.', '');
    elsif s ~ '^-?\d{1,3}(,\d{3})+$' then s := replace(s, ',', '');
    end if;
    if s !~ '^-?\d+$' then return null; end if;
    n := s::numeric;
  end if;
  if n <> round(n) or abs(n) > 1e13 then return null; end if;
  return n::bigint;
end $_$;


ALTER FUNCTION "public"."stc_int"("j" "jsonb") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."stc_lim_set"("p_uid" "uuid", "p_per" "text", "p_cat" "text", "p_v" "jsonb") RETURNS "void"
    LANGUAGE "plpgsql"
    AS $$
declare v_per text := btrim(coalesce(p_per, '')); v_cat text := btrim(coalesce(p_cat, '')); v_val bigint;
begin
  if v_per not in ('Ngày', 'Tháng') then raise exception 'Kỳ phải là Ngày hoặc Tháng'; end if;
  if p_v is null or jsonb_typeof(p_v) = 'null' or btrim(p_v #>> '{}') = '' then v_val := 0; else v_val := public.stc_int(p_v); end if;
  if v_val is null or v_val < 0 then raise exception 'Hạn mức phải là số nguyên từ 0 trở lên'; end if;

  -- XÓA (v = 0) phải chạy TRƯỚC bước kiểm tra hạng mục: hạn mức của hạng mục đã bị xóa vẫn phải xóa được.
  if v_val = 0 then delete from public.limits where user_id = p_uid and per = v_per and cat = v_cat; return; end if;

  if v_cat <> '' and not exists (select 1 from public.categories where user_id = p_uid and t = 'Chi' and p = v_cat) then
    raise exception 'Hạng mục "%" không có trong DanhMuc (loại Chi)', v_cat;
  end if;
  if not exists (select 1 from public.limits where user_id = p_uid and per = v_per and cat = v_cat)
     and (select count(*) from public.limits where user_id = p_uid) >= 200 then raise exception 'Đã đủ 200 hạn mức'; end if;
  insert into public.limits (user_id, per, cat, v) values (p_uid, v_per, v_cat, v_val)
  on conflict (user_id, per, cat) do update set v = excluded.v;
end $$;


ALTER FUNCTION "public"."stc_lim_set"("p_uid" "uuid", "p_per" "text", "p_cat" "text", "p_v" "jsonb") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."stc_log_login"("p_uid" "uuid", "p_ip" "text", "p_dev" "text", "p_method" "text", "p_ok" boolean, "p_lim" integer, "p_win_s" integer) RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare v_nf int; v_prev jsonb := '[]'::jsonb; v_oldest timestamptz; v_wait int;
begin
  perform pg_advisory_xact_lock(hashtext('stc:ip:' || coalesce(p_ip, '')));
  select count(*) into v_nf from public.login_events
   where ip = p_ip and not ok and not cleared and created_at > now() - make_interval(secs => p_win_s);
  if p_ok and p_lim > 0 and v_nf >= p_lim then
    select min(created_at) into v_oldest from (
      select created_at from public.login_events
       where ip = p_ip and not ok and not cleared and created_at > now() - make_interval(secs => p_win_s)
       order by created_at desc limit p_lim) t;
    v_wait := greatest(1, ceil(extract(epoch from (v_oldest + make_interval(secs => p_win_s) - now())))::int);
    return jsonb_build_object('locked', true, 'wait', v_wait, 'prev', '[]'::jsonb);
  end if;
  if p_ok and p_uid is not null then
    select coalesce(jsonb_agg(jsonb_build_object('ip', ip, 'd', device)), '[]'::jsonb) into v_prev
      from (select ip, device from public.login_events where user_id = p_uid and ok order by created_at desc limit 40) t;
  end if;
  insert into public.login_events (user_id, ok, method, ip, device) values (p_uid, p_ok, left(coalesce(p_method, ''), 30), left(coalesce(p_ip, ''), 60), left(coalesce(p_dev, ''), 60));
  -- Đăng nhập đúng chỉ xóa nợ của CHÍNH tài khoản đó. (Nếu xóa nợ cả IP thì kẻ có tài khoản riêng chỉ cần đăng nhập xen kẽ là né được giới hạn đoán mật khẩu.)
  if p_ok and p_uid is not null then
    update public.login_events set cleared = true where user_id = p_uid and not ok and not cleared;
  end if;
  return jsonb_build_object('prev', v_prev, 'n', v_nf + case when p_ok then 0 else 1 end);
end $$;


ALTER FUNCTION "public"."stc_log_login"("p_uid" "uuid", "p_ip" "text", "p_dev" "text", "p_method" "text", "p_ok" boolean, "p_lim" integer, "p_win_s" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."stc_newid"() RETURNS "text"
    LANGUAGE "sql"
    AS $$
  select substr(md5(random()::text || clock_timestamp()::text || txid_current()::text), 1, 12)
$$;


ALTER FUNCTION "public"."stc_newid"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."stc_now"() RETURNS "text"
    LANGUAGE "sql" STABLE
    AS $$
  select to_char(now() at time zone 'Asia/Ho_Chi_Minh', 'YYYY-MM-DD HH24:MI:SS')
$$;


ALTER FUNCTION "public"."stc_now"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."stc_on_user_created"() RETURNS "trigger"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
begin
  begin perform public.stc_seed_defaults(new.id);
  exception when others then null;
  end;
  return new;
end $$;


ALTER FUNCTION "public"."stc_on_user_created"() OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."stc_reset_cancel"("p_uid" "uuid") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
begin
  update public.password_resets
     set code_hash = '', sent_at = now() - interval '61 seconds', sends = greatest(sends - 1, 0)
   where user_id = p_uid;
end $$;


ALTER FUNCTION "public"."stc_reset_cancel"("p_uid" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."stc_reset_check"("p_uid" "uuid", "p_hash" "text") RETURNS boolean
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare r public.password_resets%rowtype;
begin
  select * into r from public.password_resets where user_id = p_uid for update;
  if not found or r.code_hash = '' or r.expires_at <= now() or r.attempts >= 5 then return false; end if;
  if r.code_hash <> p_hash then
    update public.password_resets set attempts = attempts + 1 where user_id = p_uid;
    return false;
  end if;
  return true;
end $$;


ALTER FUNCTION "public"."stc_reset_check"("p_uid" "uuid", "p_hash" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."stc_reset_done"("p_uid" "uuid") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
begin
  update public.password_resets set code_hash = '' where user_id = p_uid;
end $$;


ALTER FUNCTION "public"."stc_reset_done"("p_uid" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."stc_reset_issue"("p_uid" "uuid", "p_hash" "text") RETURNS boolean
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare r public.password_resets%rowtype;
begin
  insert into public.password_resets (user_id) values (p_uid) on conflict do nothing;
  select * into r from public.password_resets where user_id = p_uid for update;
  if r.sends > 0 and r.sent_at > now() - interval '60 seconds' then return false; end if;
  if r.window_start <= now() - interval '1 hour' then r.window_start := now(); r.sends := 0; end if;
  if r.sends >= 5 then return false; end if;
  update public.password_resets set code_hash = p_hash, expires_at = now() + interval '15 minutes', attempts = 0,
    sent_at = now(), window_start = r.window_start, sends = r.sends + 1 where user_id = p_uid;
  return true;
end $$;


ALTER FUNCTION "public"."stc_reset_issue"("p_uid" "uuid", "p_hash" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."stc_reset_use"("p_uid" "uuid", "p_hash" "text") RETURNS boolean
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare r public.password_resets%rowtype;
begin
  select * into r from public.password_resets where user_id = p_uid for update;
  if not found or r.code_hash = '' or r.expires_at <= now() or r.attempts >= 5 then return false; end if;
  if r.code_hash <> p_hash then
    update public.password_resets set attempts = attempts + 1 where user_id = p_uid;
    return false;
  end if;
  update public.password_resets set code_hash = '' where user_id = p_uid;
  return true;
end $$;


ALTER FUNCTION "public"."stc_reset_use"("p_uid" "uuid", "p_hash" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."stc_restore"("p_uid" "uuid", "p_at" "text", "p_kind" "text", "p_id" "text") RETURNS "void"
    LANGUAGE "plpgsql"
    AS $$
declare r public.trash%rowtype; v_id text; v_at text;
begin
  select * into r from public.trash where user_id = p_uid and at = p_at and k = p_kind and restored = '' and (coalesce(p_id, '') = '' or id = p_id) order by seq desc limit 1;
  if not found then
    if exists (select 1 from public.trash where user_id = p_uid and at = p_at and k = p_kind and restored <> '' and (coalesce(p_id, '') = '' or id = p_id)) then return; end if;
    raise exception 'Không tìm thấy mục đã xóa';
  end if;
  if p_kind = 'gd' then
    v_id := r.id; if v_id = '' or left(v_id, 1) = '@' then v_id := public.stc_newid(); end if;
    if not exists (select 1 from public.transactions where user_id = p_uid and id = v_id) then
      if not exists (select 1 from public.accounts where user_id = p_uid and name = r.acc) then
        raise exception 'Chưa khôi phục được giao dịch này: Tài khoản "%" không còn trong tab TaiKhoan. Hãy khôi phục tài khoản (mục Thùng rác) trước.', r.acc;
      end if;
      if r.type = 'Chuyển khoản' and r.acc_to <> '' and not exists (select 1 from public.accounts where user_id = p_uid and name = r.acc_to) then
        raise exception 'Chưa khôi phục được giao dịch này: Tài khoản nhận "%" không còn trong tab TaiKhoan. Hãy khôi phục tài khoản (mục Thùng rác) trước.', r.acc_to;
      end if;
      v_at := case when r.tx_at <> '' then r.tx_at else to_char(now() at time zone 'Asia/Ho_Chi_Minh', 'YYYY-MM-DD"T"HH24:MI:SS') end;
      insert into public.transactions (user_id, id, date, type, amount, acc, acc_to, cat, sub, note, at)
      values (p_uid, v_id, r.date::date, r.type, r.amount, r.acc, r.acc_to, r.cat, r.sub, r.note, v_at);
    end if;
  elsif p_kind = 'tk' then
    perform public.stc_acc_save(p_uid, jsonb_build_object('name', r.id, 'type', r.type, 'open', r.amount, 'skip', r.acc = '1'), null);
  elsif p_kind = 'dm' then
    perform public.stc_cat_save(p_uid, jsonb_build_object('t', r.type, 'p', r.cat, 'c', r.sub), null);
  end if;
  update public.trash set restored = public.stc_now() where seq = r.seq;
end $$;


ALTER FUNCTION "public"."stc_restore"("p_uid" "uuid", "p_at" "text", "p_kind" "text", "p_id" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."stc_seed_defaults"("p_uid" "uuid") RETURNS integer
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare n integer;
begin
  if exists (select 1 from public.categories where user_id = p_uid) then return 0; end if;
  insert into public.categories (user_id, t, p, c)
  select p_uid, v.t, v.p, v.c
    from (values
      (1, 'Chi', 'Trả nợ', 'Trả nợ'),
      (2, 'Thu', 'Lương', 'Lương Mindx'),
      (3, 'Thu', 'Lương', 'Gia Đình'),
      (4, 'Chi', 'Nhà cửa', 'Thuê nhà'),
      (5, 'Chi', 'Ăn uống', 'Drink'),
      (6, 'Chi', 'Ăn uống', 'Ăn trưa'),
      (7, 'Chi', 'Ăn uống', 'Ăn tối'),
      (8, 'Thu', 'Lương', 'Grab'),
      (9, 'Chi', 'Đi lại', 'Xăng xe'),
      (10, 'Chi', 'Mua sắm', 'Shopee'),
      (11, 'Chi', 'Đi lại', 'Gửi xe'),
      (12, 'Chi', 'Ăn uống', 'Ăn vặt'),
      (13, 'Chi', 'Mua sắm', 'Đồ điện tử, công nghệ'),
      (14, 'Thu', 'Thu khác', 'Thu khác'),
      (15, 'Chi', 'Đi lại', 'Taxi/Grab/xe buýt'),
      (16, 'Chi', 'Sức khỏe', 'Hair'),
      (17, 'Chi', 'Mua sắm', 'Tạp Hóa'),
      (18, 'Chi', 'Sức khỏe', 'Pharmacity'),
      (19, 'Chi', 'Mua sắm', 'Đi chợ/siêu thị'),
      (20, 'Chi', 'Mua sắm', 'Vé số'),
      (21, 'Thu', 'Lương', 'Tip Grab'),
      (22, 'Chi', 'Ăn uống', 'Ăn sáng'),
      (23, 'Chi', 'Mua sắm', 'Tiktok'),
      (24, 'Thu', 'Đầu tư & lãi', 'Tiền Lãi'),
      (25, 'Chi', 'Ăn uống', 'Ăn khuya'),
      (26, 'Chi', 'Cân Đối', 'Điều Chỉnh Số Dư'),
      (27, 'Thu', 'Cân Đối', 'Điều Chỉnh Số Dư'),
      (28, 'Chi', 'Đi lại', 'Sữa Xe'),
      (29, 'Chi', 'Giải trí', 'Xem Phim'),
      (30, 'Chi', 'Giải trí', 'Khác'),
      (31, 'Chi', 'Giải trí', 'Du lịch'),
      (32, 'Chi', 'Hiếu hỉ', 'Sinh Nhật'),
      (33, 'Chi', 'Hiếu hỉ', 'Hiếu Hỉ'),
      (34, 'Chi', 'Hiếu hỉ', 'PS'),
      (35, 'Chi', 'Học tập', 'Học phí'),
      (36, 'Chi', 'Khác', 'Chi khác'),
      (37, 'Chi', 'Liên lạc', 'Card ĐT'),
      (38, 'Chi', 'Liên lạc', 'CCIC'),
      (39, 'Chi', 'Liên lạc', 'iCloud'),
      (40, 'Chi', 'Mua sắm', 'Shop'),
      (41, 'Chi', 'Nhà cửa', 'Internet, truyền hình'),
      (42, 'Chi', 'Nhà cửa', 'Nước'),
      (43, 'Chi', 'Nhà cửa', 'Gas'),
      (44, 'Chi', 'Nhà cửa', 'Sửa chữa nhà cửa'),
      (45, 'Chi', 'Nhà cửa', 'Điện'),
      (46, 'Chi', 'Nhà cửa', 'Đồ dùng gia đình'),
      (47, 'Thu', 'Quà tặng', 'Được cho, tặng'),
      (48, 'Chi', 'Sức khỏe', 'Khám bệnh'),
      (49, 'Chi', 'Sức khỏe', 'Thể thao'),
      (50, 'Thu', 'Thưởng', 'Thưởng, hoa hồng'),
      (51, 'Chi', 'Tiết Kiệm', 'Tiết Kiệm')
    ) as v(ord, t, p, c)
   order by v.ord;                                   -- giữ đúng thứ tự (cột seq tự tăng theo thứ tự chèn)
  get diagnostics n = row_count;
  update public.profiles set rev = rev + 1 where user_id = p_uid;   -- để máy đang mở tải lại hạng mục mới
  return n;
end $$;


ALTER FUNCTION "public"."stc_seed_defaults"("p_uid" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."stc_signup_cancel"("p_email" "text") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
begin
  update public.signup_codes
     set code_hash = '', sent_at = now() - interval '61 seconds', sends = greatest(sends - 1, 0)
   where email = p_email;
end $$;


ALTER FUNCTION "public"."stc_signup_cancel"("p_email" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."stc_signup_check"("p_email" "text", "p_hash" "text") RETURNS boolean
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare r public.signup_codes%rowtype;
begin
  select * into r from public.signup_codes where email = p_email for update;
  if not found or r.code_hash = '' or r.expires_at <= now() or r.attempts >= 5 then return false; end if;
  if r.code_hash <> p_hash then
    update public.signup_codes set attempts = attempts + 1 where email = p_email;
    return false;
  end if;
  return true;
end $$;


ALTER FUNCTION "public"."stc_signup_check"("p_email" "text", "p_hash" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."stc_signup_done"("p_email" "text") RETURNS "void"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
begin
  update public.signup_codes set code_hash = '' where email = p_email;
end $$;


ALTER FUNCTION "public"."stc_signup_done"("p_email" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."stc_signup_gate"("p_ip" "text", "p_per_ip" integer, "p_max_users" integer) RETURNS "text"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public', 'auth'
    AS $$
begin
  if (select count(*) from auth.users) >= p_max_users then return 'full'; end if;
  if (select count(*) from public.login_events where method = 'Đăng ký' and user_id is null and ip = p_ip and created_at > now() - interval '1 hour') >= p_per_ip then return 'ip'; end if;
  return 'ok';
end $$;


ALTER FUNCTION "public"."stc_signup_gate"("p_ip" "text", "p_per_ip" integer, "p_max_users" integer) OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."stc_signup_issue"("p_email" "text", "p_hash" "text") RETURNS boolean
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare r public.signup_codes%rowtype;
begin
  delete from public.signup_codes where sent_at < now() - interval '1 day';
  insert into public.signup_codes (email) values (p_email) on conflict do nothing;
  select * into r from public.signup_codes where email = p_email for update;
  if r.sends > 0 and r.sent_at > now() - interval '60 seconds' then return false; end if;
  if r.window_start <= now() - interval '1 hour' then r.window_start := now(); r.sends := 0; end if;
  if r.sends >= 5 then return false; end if;
  update public.signup_codes set code_hash = p_hash, expires_at = now() + interval '15 minutes', attempts = 0,
    sent_at = now(), window_start = r.window_start, sends = r.sends + 1 where email = p_email;
  return true;
end $$;


ALTER FUNCTION "public"."stc_signup_issue"("p_email" "text", "p_hash" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."stc_signup_use"("p_email" "text", "p_hash" "text") RETURNS boolean
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare r public.signup_codes%rowtype;
begin
  select * into r from public.signup_codes where email = p_email for update;
  if not found or r.code_hash = '' or r.expires_at <= now() or r.attempts >= 5 then return false; end if;
  if r.code_hash <> p_hash then
    update public.signup_codes set attempts = attempts + 1 where email = p_email;
    return false;
  end if;
  update public.signup_codes set code_hash = '' where email = p_email;
  return true;
end $$;


ALTER FUNCTION "public"."stc_signup_use"("p_email" "text", "p_hash" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."stc_stamp"("p_uid" "uuid") RETURNS "text"
    LANGUAGE "plpgsql"
    AS $$
declare v_now timestamp := now() at time zone 'Asia/Ho_Chi_Minh'; v_last timestamp;
begin
  begin select max(at)::timestamp into v_last from public.trash where user_id = p_uid;
  exception when others then v_last := null; end;
  if v_last is null or v_last > v_now + interval '10 minutes' then return to_char(v_now, 'YYYY-MM-DD HH24:MI:SS'); end if;
  return to_char(greatest(v_now, v_last + interval '1 second'), 'YYYY-MM-DD HH24:MI:SS');
end $$;


ALTER FUNCTION "public"."stc_stamp"("p_uid" "uuid") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."stc_sync"("p_uid" "uuid", "p_ops" "jsonb", "p_rev" "text", "p_fast" boolean, "p_sid" "text") RETURNS "jsonb"
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare
  v_ops jsonb := case when jsonb_typeof(p_ops) = 'array' then p_ops else '[]'::jsonb end;
  v_rest jsonb := '[]'::jsonb; v_has_sess boolean := false; v_sess jsonb; v_sid text := btrim(coalesce(p_sid, ''));
  o jsonb; v_op text; v_rev bigint; v_purged jsonb := '[]'::jsonb; v_notes jsonb; v_n text; v_state jsonb;
begin
  perform pg_advisory_xact_lock(hashtext('stc:' || p_uid::text));   -- thay cho LockService: mỗi lần chỉ một yêu cầu ghi
  insert into public.profiles (user_id) values (p_uid) on conflict do nothing;
  select sess into v_sess from public.profiles where user_id = p_uid;

  for o in select value from jsonb_array_elements(v_ops) loop   -- tách thao tác phiên (sess.*) ra khỏi thao tác dữ liệu
    if coalesce(o->>'op', '') like 'sess.%' then
      v_has_sess := true;
      if v_sid <> '' then
        if o->>'op' = 'sess.login' then v_sess := jsonb_build_array(v_sid);
        elsif o->>'op' = 'sess.join' then
          select coalesce(jsonb_agg(e order by ord), '[]'::jsonb) into v_sess
            from jsonb_array_elements(coalesce(v_sess, '[]'::jsonb)) with ordinality t(e, ord) where e <> to_jsonb(v_sid);
          v_sess := v_sess || to_jsonb(v_sid);
          if jsonb_array_length(v_sess) > 2 then
            select coalesce(jsonb_agg(e order by ord), '[]'::jsonb) into v_sess
              from jsonb_array_elements(v_sess) with ordinality t(e, ord) where ord > jsonb_array_length(v_sess) - 2;
          end if;
        end if;
        update public.profiles set sess = v_sess where user_id = p_uid;
      end if;
    else v_rest := v_rest || jsonb_build_array(o); end if;
  end loop;
  v_ops := v_rest;

  if v_sid <> '' and v_sess is not null and not (v_sess @> to_jsonb(v_sid)) then
    return jsonb_build_object('ok', false, 'sess', false, 'err', 'Phiên đã bị khóa vì có thiết bị khác đăng nhập');
  end if;
  if v_has_sess and jsonb_array_length(v_ops) = 0 then return jsonb_build_object('ok', true, 'sess', true); end if;

  if jsonb_array_length(v_ops) > 0 then
    for o in select value from jsonb_array_elements(v_ops) loop
      v_op := coalesce(o->>'op', '');
      if    v_op = 'tx.save'  then perform public.stc_tx_save(p_uid, o->'row');
      elsif v_op = 'tx.del'   then perform public.stc_tx_del(p_uid, btrim(o->>'id'));
      elsif v_op = 'tx.purge' then v_n := public.stc_tx_purge(p_uid, btrim(o->>'id')); if v_n <> '' then v_purged := v_purged || to_jsonb(v_n); end if;
      elsif v_op = 'acc.save' then perform public.stc_acc_save(p_uid, o->'acc', o->>'old');
      elsif v_op = 'acc.del'  then perform public.stc_acc_del(p_uid, btrim(o->>'name'));
      elsif v_op = 'cat.save' then perform public.stc_cat_save(p_uid, o->'cat', o->'old');
      elsif v_op = 'cat.del'  then perform public.stc_cat_del(p_uid, o->'cat');
      elsif v_op = 'lim.set'  then perform public.stc_lim_set(p_uid, o->>'per', o->>'cat', o->'v');
      elsif v_op = 'restore'  then perform public.stc_restore(p_uid, o->>'at', o->>'kind', o->>'id');
      elsif v_op = 'trash.purge' then v_notes := public.stc_trash_purge(p_uid, o->'items'); v_purged := v_purged || v_notes;
      else raise exception 'Thao tác không hợp lệ: %', v_op; end if;
    end loop;
    update public.profiles set rev = rev + 1 where user_id = p_uid;
    if coalesce(p_fast, false) then
      return jsonb_build_object('ok', true, 'fast', true, 'purged', v_purged, 'sess', v_sid <> '');
    end if;
  end if;

  select rev into v_rev from public.profiles where user_id = p_uid;
  if jsonb_array_length(v_ops) = 0 and coalesce(p_rev, '') = v_rev::text then
    return jsonb_build_object('ok', true, 'same', true, 'rev', v_rev::text, 'sess', v_sid <> '');
  end if;

  v_state := jsonb_build_object(
    'ok', true, 'rev', v_rev::text, 'ver', 'sb1', 'purged', v_purged, 'sess', v_sid <> '',
    'tx', coalesce((select jsonb_agg(jsonb_build_object('id', id, 'date', to_char(date, 'YYYY-MM-DD'), 'type', type, 'amount', amount,
            'acc', acc, 'accTo', acc_to, 'cat', cat, 'sub', sub, 'note', note,
            'at', case when at = '' then '' else to_char(date, 'YYYY-MM-DD') || 'T' || substr(at, 12, 8) end)
            order by date desc, at desc, seq desc) from public.transactions where user_id = p_uid), '[]'::jsonb),
    'acc', coalesce((select jsonb_agg(jsonb_build_object('name', name, 'type', type, 'open', open_bal, 'skip', skip) order by seq)
            from public.accounts where user_id = p_uid), '[]'::jsonb),
    'cat', coalesce((select jsonb_agg(jsonb_build_object('t', t, 'p', p, 'c', c) order by seq) from public.categories where user_id = p_uid), '[]'::jsonb),
    'lim', coalesce((select jsonb_agg(jsonb_build_object('per', per, 'cat', cat, 'v', v) order by seq) from public.limits where user_id = p_uid), '[]'::jsonb),
    'trash', coalesce((select jsonb_agg(jsonb_build_object('at', at, 'k', k, 'id', id, 'date', date, 'type', type, 'amount', amount,
            'acc', acc, 'accTo', acc_to, 'cat', cat, 'sub', sub, 'note', note) order by seq desc)
            from (select * from public.trash where user_id = p_uid and restored = '' order by seq desc limit 1000) tt), '[]'::jsonb),
    'issues', '[]'::jsonb);
  return v_state;
end $$;


ALTER FUNCTION "public"."stc_sync"("p_uid" "uuid", "p_ops" "jsonb", "p_rev" "text", "p_fast" boolean, "p_sid" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."stc_trash_purge"("p_uid" "uuid", "p_items" "jsonb") RETURNS "jsonb"
    LANGUAGE "plpgsql"
    AS $$
declare it jsonb; v_seq bigint; v_notes jsonb := '[]'::jsonb; v_kind text; v_note text;
begin
  if p_items is null or jsonb_typeof(p_items) <> 'array' then return v_notes; end if;
  for it in select value from jsonb_array_elements(p_items) loop
    continue when coalesce(it->>'at', '') = '';
    v_kind := it->>'kind';
    select seq, note into v_seq, v_note from public.trash
     where user_id = p_uid and at = it->>'at' and k = v_kind and restored = '' and (coalesce(it->>'id', '') = '' or id = it->>'id') order by seq desc limit 1;
    continue when v_seq is null;
    delete from public.trash where seq = v_seq;
    if v_kind = 'gd' and coalesce(v_note, '') <> '' then v_notes := v_notes || to_jsonb(v_note); end if;
    v_seq := null; v_note := null;
  end loop;
  return v_notes;
end $$;


ALTER FUNCTION "public"."stc_trash_purge"("p_uid" "uuid", "p_items" "jsonb") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."stc_tx_del"("p_uid" "uuid", "p_id" "text") RETURNS "void"
    LANGUAGE "plpgsql"
    AS $$
declare t public.transactions%rowtype;
begin
  select * into t from public.transactions where user_id = p_uid and id = p_id;
  if not found then return; end if;
  insert into public.trash (user_id, at, k, id, date, type, amount, acc, acc_to, cat, sub, note, tx_at)
  values (p_uid, public.stc_stamp(p_uid), 'gd', t.id, to_char(t.date, 'YYYY-MM-DD'), t.type, t.amount, t.acc, t.acc_to, t.cat, t.sub, t.note, t.at);
  delete from public.transactions where user_id = p_uid and id = p_id;
end $$;


ALTER FUNCTION "public"."stc_tx_del"("p_uid" "uuid", "p_id" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."stc_tx_purge"("p_uid" "uuid", "p_id" "text") RETURNS "text"
    LANGUAGE "plpgsql"
    AS $$
declare v_note text;
begin
  delete from public.transactions where user_id = p_uid and id = p_id returning note into v_note;
  return coalesce(v_note, '');
end $$;


ALTER FUNCTION "public"."stc_tx_purge"("p_uid" "uuid", "p_id" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."stc_tx_save"("p_uid" "uuid", "r" "jsonb") RETURNS "void"
    LANGUAGE "plpgsql"
    AS $$
declare
  v_id text := btrim(coalesce(r->>'id', '')); v_type text := btrim(coalesce(r->>'type', ''));
  v_amt bigint := public.stc_int(r->'amount'); v_date date; v_ds text := btrim(coalesce(r->>'date', ''));
  v_acc text := btrim(coalesce(r->>'acc', '')); v_to text := btrim(coalesce(r->>'accTo', ''));
  v_cat text := btrim(coalesce(r->>'cat', '')); v_sub text := btrim(coalesce(r->>'sub', ''));
  v_note text := coalesce(r->>'note', ''); v_in text := coalesce(r->>'at', ''); v_at text; v_old public.transactions%rowtype; v_has boolean := false;
begin
  if v_type not in ('Chi','Thu','Chuyển khoản','Điều chỉnh') then raise exception 'Loại "%" không hợp lệ (chỉ: Chi, Thu, Chuyển khoản, Điều chỉnh)', v_type; end if;
  begin v_date := v_ds::date; exception when others then raise exception 'Ngày không hợp lệ'; end;
  if v_ds !~ '^\d{4}-\d{2}-\d{2}' or extract(year from v_date) < 2000 or extract(year from v_date) > extract(year from now()) + 5 then
    raise exception 'Năm % bất thường (phải trong 2000–%)', extract(year from v_date), extract(year from now()) + 5;
  end if;
  if v_amt is null then raise exception 'Số tiền phải là số nguyên (không dùng dấu thập phân)'; end if;
  if v_type = 'Điều chỉnh' then
    if v_amt = 0 then raise exception 'Số tiền điều chỉnh phải khác 0'; end if;
  elsif v_amt <= 0 then raise exception 'Số tiền phải lớn hơn 0'; end if;
  if v_type = 'Chuyển khoản' then v_cat := ''; v_sub := '';
  elsif v_type = 'Điều chỉnh' then v_cat := ''; v_sub := ''; v_to := '';
  else v_to := ''; end if;

  if v_id <> '' and left(v_id, 1) <> '@' then
    select * into v_old from public.transactions where user_id = p_uid and id = v_id; v_has := found;
  else v_id := public.stc_newid(); end if;

  if v_in ~ '^\d{4}-\d{2}-\d{2}[T ]\d{2}:\d{2}' then
    v_at := substr(v_in, 1, 10) || 'T' || substr(v_in, 12, 5) || case when length(v_in) >= 19 and substr(v_in, 17, 1) = ':' then substr(v_in, 17, 3) else ':00' end;
  elsif v_has and v_old.at <> '' then v_at := v_old.at;
  else v_at := to_char(now() at time zone 'Asia/Ho_Chi_Minh', 'YYYY-MM-DD"T"HH24:MI:SS'); end if;

  insert into public.transactions (user_id, id, date, type, amount, acc, acc_to, cat, sub, note, at)
  values (p_uid, v_id, v_date, v_type, v_amt, v_acc, v_to, v_cat, v_sub, v_note, v_at)
  on conflict (user_id, id) do update set date = excluded.date, type = excluded.type, amount = excluded.amount, acc = excluded.acc,
    acc_to = excluded.acc_to, cat = excluded.cat, sub = excluded.sub, note = excluded.note, at = excluded.at;

  if not v_has then   -- tạo mới (kể cả khôi phục qua tx.save): đánh dấu bản trong thùng rác là đã khôi phục
    update public.trash set restored = public.stc_now() where user_id = p_uid and k = 'gd' and restored = '' and id = v_id;
  end if;
end $$;


ALTER FUNCTION "public"."stc_tx_save"("p_uid" "uuid", "r" "jsonb") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."stc_uid_by_email"("p_email" "text") RETURNS "uuid"
    LANGUAGE "sql" STABLE SECURITY DEFINER
    SET "search_path" TO 'public', 'auth'
    AS $$
  select id from auth.users where lower(email) = lower(btrim(p_email)) limit 1
$$;


ALTER FUNCTION "public"."stc_uid_by_email"("p_email" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."tg_first"("p_key" "text") RETURNS boolean
    LANGUAGE "plpgsql" SECURITY DEFINER
    SET "search_path" TO 'public'
    AS $$
declare n int;
begin
  delete from public.tg_dedupe where created_at < now() - interval '90 seconds';
  insert into public.tg_dedupe (key) values (p_key) on conflict do nothing;
  get diagnostics n = row_count;
  return n = 1;
end $$;


ALTER FUNCTION "public"."tg_first"("p_key" "text") OWNER TO "postgres";


CREATE OR REPLACE FUNCTION "public"."touch_updated"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$ begin new.updated_at = now(); return new; end $$;


ALTER FUNCTION "public"."touch_updated"() OWNER TO "postgres";

SET default_tablespace = '';

SET default_table_access_method = "heap";


CREATE TABLE IF NOT EXISTS "public"."accounts" (
    "user_id" "uuid" NOT NULL,
    "name" "text" NOT NULL,
    "type" "text" DEFAULT ''::"text" NOT NULL,
    "open_bal" bigint DEFAULT 0 NOT NULL,
    "skip" boolean DEFAULT false NOT NULL,
    "seq" bigint NOT NULL,
    CONSTRAINT "accounts_name_check" CHECK (("btrim"("name") <> ''::"text")),
    CONSTRAINT "accounts_type_check" CHECK ((("type" = ''::"text") OR ("type" = ANY (ARRAY['Tiền mặt'::"text", 'Ngân hàng'::"text", 'Thẻ tín dụng'::"text", 'Ví điện tử'::"text", 'Tiết kiệm'::"text", 'Giữ Hộ'::"text"]))))
);


ALTER TABLE "public"."accounts" OWNER TO "postgres";


ALTER TABLE "public"."accounts" ALTER COLUMN "seq" ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME "public"."accounts_seq_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);



CREATE TABLE IF NOT EXISTS "public"."categories" (
    "user_id" "uuid" NOT NULL,
    "t" "text" NOT NULL,
    "p" "text" NOT NULL,
    "c" "text" NOT NULL,
    "seq" bigint NOT NULL,
    CONSTRAINT "categories_c_check" CHECK (("btrim"("c") <> ''::"text")),
    CONSTRAINT "categories_p_check" CHECK (("btrim"("p") <> ''::"text")),
    CONSTRAINT "categories_t_check" CHECK (("t" = ANY (ARRAY['Chi'::"text", 'Thu'::"text"])))
);


ALTER TABLE "public"."categories" OWNER TO "postgres";


ALTER TABLE "public"."categories" ALTER COLUMN "seq" ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME "public"."categories_seq_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);



CREATE TABLE IF NOT EXISTS "public"."cfg" (
    "user_id" "uuid" NOT NULL,
    "k" "text" NOT NULL,
    "t" bigint NOT NULL,
    "v" "text" NOT NULL
);


ALTER TABLE "public"."cfg" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."limits" (
    "user_id" "uuid" NOT NULL,
    "per" "text" NOT NULL,
    "cat" "text" DEFAULT ''::"text" NOT NULL,
    "v" bigint NOT NULL,
    "seq" bigint NOT NULL,
    CONSTRAINT "limits_per_check" CHECK (("per" = ANY (ARRAY['Ngày'::"text", 'Tháng'::"text"]))),
    CONSTRAINT "limits_v_check" CHECK (("v" > 0))
);


ALTER TABLE "public"."limits" OWNER TO "postgres";


ALTER TABLE "public"."limits" ALTER COLUMN "seq" ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME "public"."limits_seq_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);



CREATE TABLE IF NOT EXISTS "public"."login_events" (
    "id" bigint NOT NULL,
    "user_id" "uuid",
    "ok" boolean NOT NULL,
    "method" "text",
    "ip" "text",
    "device" "text",
    "cleared" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "hidden" boolean DEFAULT false NOT NULL
);


ALTER TABLE "public"."login_events" OWNER TO "postgres";


ALTER TABLE "public"."login_events" ALTER COLUMN "id" ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME "public"."login_events_id_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);



CREATE TABLE IF NOT EXISTS "public"."passkeys" (
    "user_id" "uuid" NOT NULL,
    "cred_id" "text" NOT NULL,
    "public_key" "text" NOT NULL,
    "alg" integer NOT NULL,
    "counter" bigint DEFAULT 0 NOT NULL,
    "name" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "last_used" timestamp with time zone,
    CONSTRAINT "passkeys_alg_check" CHECK (("alg" = ANY (ARRAY['-7'::integer, '-8'::integer, '-257'::integer]))),
    CONSTRAINT "passkeys_cred_id_check" CHECK (("length"("cred_id") <= 400))
);


ALTER TABLE "public"."passkeys" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."password_resets" (
    "user_id" "uuid" NOT NULL,
    "code_hash" "text" DEFAULT ''::"text" NOT NULL,
    "expires_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "attempts" integer DEFAULT 0 NOT NULL,
    "sent_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "window_start" timestamp with time zone DEFAULT "now"() NOT NULL,
    "sends" integer DEFAULT 0 NOT NULL
);


ALTER TABLE "public"."password_resets" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."profiles" (
    "user_id" "uuid" NOT NULL,
    "rev" bigint DEFAULT 1 NOT NULL,
    "sess" "jsonb",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "is_admin" boolean DEFAULT false NOT NULL,
    "revoked_at" bigint DEFAULT 0 NOT NULL,
    "display_name" "text" DEFAULT ''::"text" NOT NULL
);


ALTER TABLE "public"."profiles" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."props" (
    "k" "text" NOT NULL,
    "v" "text" DEFAULT ''::"text" NOT NULL,
    "t" bigint DEFAULT 0 NOT NULL
);


ALTER TABLE "public"."props" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."settings" (
    "user_id" "uuid" NOT NULL,
    "key" "text" NOT NULL,
    "value" "text" NOT NULL,
    "t" bigint DEFAULT 0 NOT NULL,
    CONSTRAINT "settings_key_check" CHECK (("key" = ANY (ARRAY['stcfg'::"text", 'stcx'::"text", 'tpl'::"text", 'goals'::"text", 'rvpref'::"text", 'lastAcc'::"text", 'snz'::"text", 'theme'::"text", 'sbc'::"text", 'fx'::"text", 'hidtabs'::"text", 'aicon'::"text"]))),
    CONSTRAINT "settings_value_check" CHECK (("length"("value") <= 400000))
);


ALTER TABLE "public"."settings" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."signup_codes" (
    "email" "text" NOT NULL,
    "code_hash" "text" DEFAULT ''::"text" NOT NULL,
    "expires_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "attempts" integer DEFAULT 0 NOT NULL,
    "sent_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "window_start" timestamp with time zone DEFAULT "now"() NOT NULL,
    "sends" integer DEFAULT 0 NOT NULL
);


ALTER TABLE "public"."signup_codes" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."tg_dedupe" (
    "key" "text" NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."tg_dedupe" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."tg_settings" (
    "user_id" "uuid" NOT NULL,
    "token_enc" "text" NOT NULL,
    "chat_id" "text" NOT NULL,
    "bot" "text" DEFAULT ''::"text" NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."tg_settings" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."transactions" (
    "user_id" "uuid" NOT NULL,
    "id" "text" NOT NULL,
    "date" "date" NOT NULL,
    "type" "text" NOT NULL,
    "amount" bigint NOT NULL,
    "acc" "text" DEFAULT ''::"text" NOT NULL,
    "acc_to" "text" DEFAULT ''::"text" NOT NULL,
    "cat" "text" DEFAULT ''::"text" NOT NULL,
    "sub" "text" DEFAULT ''::"text" NOT NULL,
    "note" "text" DEFAULT ''::"text" NOT NULL,
    "at" "text" DEFAULT ''::"text" NOT NULL,
    "seq" bigint NOT NULL,
    CONSTRAINT "transactions_type_check" CHECK (("type" = ANY (ARRAY['Chi'::"text", 'Thu'::"text", 'Chuyển khoản'::"text", 'Điều chỉnh'::"text"])))
);


ALTER TABLE "public"."transactions" OWNER TO "postgres";


ALTER TABLE "public"."transactions" ALTER COLUMN "seq" ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME "public"."transactions_seq_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);



CREATE TABLE IF NOT EXISTS "public"."trash" (
    "seq" bigint NOT NULL,
    "user_id" "uuid" NOT NULL,
    "at" "text" NOT NULL,
    "k" "text" NOT NULL,
    "id" "text" DEFAULT ''::"text" NOT NULL,
    "date" "text" DEFAULT ''::"text" NOT NULL,
    "type" "text" DEFAULT ''::"text" NOT NULL,
    "amount" bigint DEFAULT 0 NOT NULL,
    "acc" "text" DEFAULT ''::"text" NOT NULL,
    "acc_to" "text" DEFAULT ''::"text" NOT NULL,
    "cat" "text" DEFAULT ''::"text" NOT NULL,
    "sub" "text" DEFAULT ''::"text" NOT NULL,
    "note" "text" DEFAULT ''::"text" NOT NULL,
    "tx_at" "text" DEFAULT ''::"text" NOT NULL,
    "restored" "text" DEFAULT ''::"text" NOT NULL,
    CONSTRAINT "trash_k_check" CHECK (("k" = ANY (ARRAY['gd'::"text", 'tk'::"text", 'dm'::"text"])))
);


ALTER TABLE "public"."trash" OWNER TO "postgres";


ALTER TABLE "public"."trash" ALTER COLUMN "seq" ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME "public"."trash_seq_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);



CREATE TABLE IF NOT EXISTS "public"."trusted_devices" (
    "user_id" "uuid" NOT NULL,
    "id" "text" NOT NULL,
    "name" "text",
    "ip" "text",
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "last_used" timestamp with time zone DEFAULT "now"() NOT NULL,
    CONSTRAINT "trusted_devices_id_check" CHECK (("id" ~ '^[A-Za-z0-9_-]{8,32}$'::"text"))
);


ALTER TABLE "public"."trusted_devices" OWNER TO "postgres";


CREATE TABLE IF NOT EXISTS "public"."webauthn_challenges" (
    "challenge" "text" NOT NULL,
    "user_id" "uuid",
    "kind" "text" NOT NULL,
    "expires_at" timestamp with time zone DEFAULT ("now"() + '00:02:00'::interval) NOT NULL,
    CONSTRAINT "webauthn_challenges_kind_check" CHECK (("kind" = ANY (ARRAY['reg'::"text", 'get'::"text"])))
);


ALTER TABLE "public"."webauthn_challenges" OWNER TO "postgres";


ALTER TABLE ONLY "public"."accounts"
    ADD CONSTRAINT "accounts_pkey" PRIMARY KEY ("user_id", "name");



ALTER TABLE ONLY "public"."categories"
    ADD CONSTRAINT "categories_pkey" PRIMARY KEY ("user_id", "t", "c");



ALTER TABLE ONLY "public"."cfg"
    ADD CONSTRAINT "cfg_pkey" PRIMARY KEY ("user_id", "k");



ALTER TABLE ONLY "public"."limits"
    ADD CONSTRAINT "limits_pkey" PRIMARY KEY ("user_id", "per", "cat");



ALTER TABLE ONLY "public"."login_events"
    ADD CONSTRAINT "login_events_pkey" PRIMARY KEY ("id");



ALTER TABLE ONLY "public"."passkeys"
    ADD CONSTRAINT "passkeys_pkey" PRIMARY KEY ("cred_id");



ALTER TABLE ONLY "public"."password_resets"
    ADD CONSTRAINT "password_resets_pkey" PRIMARY KEY ("user_id");



ALTER TABLE ONLY "public"."profiles"
    ADD CONSTRAINT "profiles_pkey" PRIMARY KEY ("user_id");



ALTER TABLE ONLY "public"."props"
    ADD CONSTRAINT "props_pkey" PRIMARY KEY ("k");



ALTER TABLE ONLY "public"."settings"
    ADD CONSTRAINT "settings_pkey" PRIMARY KEY ("user_id", "key");



ALTER TABLE ONLY "public"."signup_codes"
    ADD CONSTRAINT "signup_codes_pkey" PRIMARY KEY ("email");



ALTER TABLE ONLY "public"."tg_dedupe"
    ADD CONSTRAINT "tg_dedupe_pkey" PRIMARY KEY ("key");



ALTER TABLE ONLY "public"."tg_settings"
    ADD CONSTRAINT "tg_settings_pkey" PRIMARY KEY ("user_id");



ALTER TABLE ONLY "public"."transactions"
    ADD CONSTRAINT "transactions_pkey" PRIMARY KEY ("user_id", "id");



ALTER TABLE ONLY "public"."trash"
    ADD CONSTRAINT "trash_pkey" PRIMARY KEY ("seq");



ALTER TABLE ONLY "public"."trusted_devices"
    ADD CONSTRAINT "trusted_devices_pkey" PRIMARY KEY ("user_id", "id");



ALTER TABLE ONLY "public"."webauthn_challenges"
    ADD CONSTRAINT "webauthn_challenges_pkey" PRIMARY KEY ("challenge");



CREATE INDEX "login_events_user_ok" ON "public"."login_events" USING "btree" ("user_id", "ok", "created_at" DESC);



CREATE INDEX "login_ip_time" ON "public"."login_events" USING "btree" ("ip", "created_at" DESC);



CREATE INDEX "login_user_time" ON "public"."login_events" USING "btree" ("user_id", "created_at" DESC);



CREATE INDEX "passkeys_user" ON "public"."passkeys" USING "btree" ("user_id");



CREATE INDEX "transactions_order" ON "public"."transactions" USING "btree" ("user_id", "date" DESC, "at" DESC);



CREATE INDEX "trash_user" ON "public"."trash" USING "btree" ("user_id", "restored", "at");



ALTER TABLE ONLY "public"."accounts"
    ADD CONSTRAINT "accounts_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "auth"."users"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."categories"
    ADD CONSTRAINT "categories_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "auth"."users"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."cfg"
    ADD CONSTRAINT "cfg_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "auth"."users"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."limits"
    ADD CONSTRAINT "limits_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "auth"."users"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."login_events"
    ADD CONSTRAINT "login_events_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "auth"."users"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."passkeys"
    ADD CONSTRAINT "passkeys_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "auth"."users"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."password_resets"
    ADD CONSTRAINT "password_resets_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "auth"."users"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."profiles"
    ADD CONSTRAINT "profiles_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "auth"."users"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."settings"
    ADD CONSTRAINT "settings_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "auth"."users"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."tg_settings"
    ADD CONSTRAINT "tg_settings_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "auth"."users"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."transactions"
    ADD CONSTRAINT "transactions_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "auth"."users"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."trash"
    ADD CONSTRAINT "trash_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "auth"."users"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."trusted_devices"
    ADD CONSTRAINT "trusted_devices_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "auth"."users"("id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."webauthn_challenges"
    ADD CONSTRAINT "webauthn_challenges_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "auth"."users"("id") ON DELETE CASCADE;



ALTER TABLE "public"."accounts" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."categories" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."cfg" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."limits" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."login_events" ENABLE ROW LEVEL SECURITY;


CREATE POLICY "own_all" ON "public"."settings" TO "authenticated" USING (("user_id" = "auth"."uid"())) WITH CHECK (("user_id" = "auth"."uid"()));



CREATE POLICY "own_read" ON "public"."accounts" FOR SELECT TO "authenticated" USING (("user_id" = "auth"."uid"()));



CREATE POLICY "own_read" ON "public"."categories" FOR SELECT TO "authenticated" USING (("user_id" = "auth"."uid"()));



CREATE POLICY "own_read" ON "public"."cfg" FOR SELECT TO "authenticated" USING (("user_id" = "auth"."uid"()));



CREATE POLICY "own_read" ON "public"."limits" FOR SELECT TO "authenticated" USING (("user_id" = "auth"."uid"()));



CREATE POLICY "own_read" ON "public"."login_events" FOR SELECT TO "authenticated" USING (("user_id" = "auth"."uid"()));



CREATE POLICY "own_read" ON "public"."passkeys" FOR SELECT TO "authenticated" USING (("user_id" = "auth"."uid"()));



CREATE POLICY "own_read" ON "public"."profiles" FOR SELECT TO "authenticated" USING (("user_id" = "auth"."uid"()));



CREATE POLICY "own_read" ON "public"."transactions" FOR SELECT TO "authenticated" USING (("user_id" = "auth"."uid"()));



CREATE POLICY "own_read" ON "public"."trash" FOR SELECT TO "authenticated" USING (("user_id" = "auth"."uid"()));



CREATE POLICY "own_read" ON "public"."trusted_devices" FOR SELECT TO "authenticated" USING (("user_id" = "auth"."uid"()));



ALTER TABLE "public"."passkeys" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."password_resets" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."profiles" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."props" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."settings" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."signup_codes" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."tg_dedupe" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."tg_settings" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."transactions" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."trash" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."trusted_devices" ENABLE ROW LEVEL SECURITY;


ALTER TABLE "public"."webauthn_challenges" ENABLE ROW LEVEL SECURITY;




ALTER PUBLICATION "supabase_realtime" OWNER TO "postgres";





GRANT USAGE ON SCHEMA "public" TO "postgres";
GRANT USAGE ON SCHEMA "public" TO "anon";
GRANT USAGE ON SCHEMA "public" TO "authenticated";
GRANT USAGE ON SCHEMA "public" TO "service_role";











































































































































































REVOKE ALL ON FUNCTION "public"."cleanup_security"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."cleanup_security"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."rls_auto_enable"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."rls_auto_enable"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."stc_acc_del"("p_uid" "uuid", "p_name" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."stc_acc_del"("p_uid" "uuid", "p_name" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."stc_acc_save"("p_uid" "uuid", "a" "jsonb", "p_old" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."stc_acc_save"("p_uid" "uuid", "a" "jsonb", "p_old" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."stc_auth_state"("p_uid" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."stc_auth_state"("p_uid" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."stc_cat_del"("p_uid" "uuid", "p_c" "jsonb") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."stc_cat_del"("p_uid" "uuid", "p_c" "jsonb") TO "service_role";



REVOKE ALL ON FUNCTION "public"."stc_cat_save"("p_uid" "uuid", "p_c" "jsonb", "p_o" "jsonb") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."stc_cat_save"("p_uid" "uuid", "p_c" "jsonb", "p_o" "jsonb") TO "service_role";



REVOKE ALL ON FUNCTION "public"."stc_int"("j" "jsonb") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."stc_int"("j" "jsonb") TO "service_role";



REVOKE ALL ON FUNCTION "public"."stc_lim_set"("p_uid" "uuid", "p_per" "text", "p_cat" "text", "p_v" "jsonb") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."stc_lim_set"("p_uid" "uuid", "p_per" "text", "p_cat" "text", "p_v" "jsonb") TO "service_role";



REVOKE ALL ON FUNCTION "public"."stc_log_login"("p_uid" "uuid", "p_ip" "text", "p_dev" "text", "p_method" "text", "p_ok" boolean, "p_lim" integer, "p_win_s" integer) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."stc_log_login"("p_uid" "uuid", "p_ip" "text", "p_dev" "text", "p_method" "text", "p_ok" boolean, "p_lim" integer, "p_win_s" integer) TO "service_role";



REVOKE ALL ON FUNCTION "public"."stc_newid"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."stc_newid"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."stc_now"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."stc_now"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."stc_on_user_created"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."stc_on_user_created"() TO "service_role";



REVOKE ALL ON FUNCTION "public"."stc_reset_cancel"("p_uid" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."stc_reset_cancel"("p_uid" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."stc_reset_check"("p_uid" "uuid", "p_hash" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."stc_reset_check"("p_uid" "uuid", "p_hash" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."stc_reset_done"("p_uid" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."stc_reset_done"("p_uid" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."stc_reset_issue"("p_uid" "uuid", "p_hash" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."stc_reset_issue"("p_uid" "uuid", "p_hash" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."stc_reset_use"("p_uid" "uuid", "p_hash" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."stc_reset_use"("p_uid" "uuid", "p_hash" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."stc_restore"("p_uid" "uuid", "p_at" "text", "p_kind" "text", "p_id" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."stc_restore"("p_uid" "uuid", "p_at" "text", "p_kind" "text", "p_id" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."stc_seed_defaults"("p_uid" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."stc_seed_defaults"("p_uid" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."stc_signup_cancel"("p_email" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."stc_signup_cancel"("p_email" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."stc_signup_check"("p_email" "text", "p_hash" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."stc_signup_check"("p_email" "text", "p_hash" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."stc_signup_done"("p_email" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."stc_signup_done"("p_email" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."stc_signup_gate"("p_ip" "text", "p_per_ip" integer, "p_max_users" integer) FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."stc_signup_gate"("p_ip" "text", "p_per_ip" integer, "p_max_users" integer) TO "service_role";



REVOKE ALL ON FUNCTION "public"."stc_signup_issue"("p_email" "text", "p_hash" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."stc_signup_issue"("p_email" "text", "p_hash" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."stc_signup_use"("p_email" "text", "p_hash" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."stc_signup_use"("p_email" "text", "p_hash" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."stc_stamp"("p_uid" "uuid") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."stc_stamp"("p_uid" "uuid") TO "service_role";



REVOKE ALL ON FUNCTION "public"."stc_sync"("p_uid" "uuid", "p_ops" "jsonb", "p_rev" "text", "p_fast" boolean, "p_sid" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."stc_sync"("p_uid" "uuid", "p_ops" "jsonb", "p_rev" "text", "p_fast" boolean, "p_sid" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."stc_trash_purge"("p_uid" "uuid", "p_items" "jsonb") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."stc_trash_purge"("p_uid" "uuid", "p_items" "jsonb") TO "service_role";



REVOKE ALL ON FUNCTION "public"."stc_tx_del"("p_uid" "uuid", "p_id" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."stc_tx_del"("p_uid" "uuid", "p_id" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."stc_tx_purge"("p_uid" "uuid", "p_id" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."stc_tx_purge"("p_uid" "uuid", "p_id" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."stc_tx_save"("p_uid" "uuid", "r" "jsonb") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."stc_tx_save"("p_uid" "uuid", "r" "jsonb") TO "service_role";



REVOKE ALL ON FUNCTION "public"."stc_uid_by_email"("p_email" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."stc_uid_by_email"("p_email" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."tg_first"("p_key" "text") FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."tg_first"("p_key" "text") TO "service_role";



REVOKE ALL ON FUNCTION "public"."touch_updated"() FROM PUBLIC;
GRANT ALL ON FUNCTION "public"."touch_updated"() TO "service_role";
























GRANT ALL ON TABLE "public"."accounts" TO "service_role";



GRANT ALL ON SEQUENCE "public"."accounts_seq_seq" TO "service_role";



GRANT ALL ON TABLE "public"."categories" TO "service_role";



GRANT ALL ON SEQUENCE "public"."categories_seq_seq" TO "service_role";



GRANT ALL ON TABLE "public"."cfg" TO "service_role";



GRANT ALL ON TABLE "public"."limits" TO "service_role";



GRANT ALL ON SEQUENCE "public"."limits_seq_seq" TO "service_role";



GRANT ALL ON TABLE "public"."login_events" TO "service_role";



GRANT ALL ON SEQUENCE "public"."login_events_id_seq" TO "service_role";



GRANT ALL ON TABLE "public"."passkeys" TO "service_role";



GRANT ALL ON TABLE "public"."password_resets" TO "service_role";



GRANT ALL ON TABLE "public"."profiles" TO "service_role";



GRANT ALL ON TABLE "public"."props" TO "service_role";



GRANT ALL ON TABLE "public"."settings" TO "service_role";



GRANT ALL ON TABLE "public"."signup_codes" TO "service_role";



GRANT ALL ON TABLE "public"."tg_dedupe" TO "service_role";



GRANT ALL ON TABLE "public"."tg_settings" TO "service_role";



GRANT ALL ON TABLE "public"."transactions" TO "service_role";



GRANT ALL ON SEQUENCE "public"."transactions_seq_seq" TO "service_role";



GRANT ALL ON TABLE "public"."trash" TO "service_role";



GRANT ALL ON SEQUENCE "public"."trash_seq_seq" TO "service_role";



GRANT ALL ON TABLE "public"."trusted_devices" TO "service_role";



GRANT ALL ON TABLE "public"."webauthn_challenges" TO "service_role";









ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "service_role";






ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "service_role";






ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "service_role";



































