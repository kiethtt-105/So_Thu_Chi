SET session_replication_role = replica;

--
-- PostgreSQL database dump
--

-- \restrict QqaCvmRFPoZjalEdNpdznsGagdlKnqiNrgqRm1mch1OhZo0V4HhIA5z15Clxt0N

-- Dumped from database version 17.12
-- Dumped by pg_dump version 17.12

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Data for Name: audit_log_entries; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: custom_oauth_providers; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: flow_state; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: users; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

INSERT INTO "auth"."users" ("instance_id", "id", "aud", "role", "email", "encrypted_password", "email_confirmed_at", "invited_at", "confirmation_token", "confirmation_sent_at", "recovery_token", "recovery_sent_at", "email_change_token_new", "email_change", "email_change_sent_at", "last_sign_in_at", "raw_app_meta_data", "raw_user_meta_data", "is_super_admin", "created_at", "updated_at", "phone", "phone_confirmed_at", "phone_change", "phone_change_token", "phone_change_sent_at", "email_change_token_current", "email_change_confirm_status", "banned_until", "reauthentication_token", "reauthentication_sent_at", "is_sso_user", "deleted_at", "is_anonymous") VALUES
	('00000000-0000-0000-0000-000000000000', '3b1c55f6-e33f-44a8-82f6-31de14b41727', 'authenticated', 'authenticated', 'kiethtt.105@gmail.com', '$2a$10$3.BgPI64icnXGxjQpMgWPefnkmdLTCYEiEIBLhW5MlxX5NGe81BeW', '2026-12-06 14:00:44.189298+00', NULL, '', NULL, '', NULL, '', '', NULL, '2026-12-07 02:58:22.21339+00', '{"provider": "email", "providers": ["email"]}', '{"email_verified": true}', NULL, '2026-12-06 14:00:44.173461+00', '2026-12-07 02:58:22.231914+00', NULL, NULL, '', '', NULL, '', 0, NULL, '', NULL, false, NULL, false),
	('00000000-0000-0000-0000-000000000000', '219992a8-2ab1-4686-9a26-e447ee0ed06b', 'authenticated', 'authenticated', 'kiethtt@mindx.net.vn', '$2a$10$8X1nUzomkItxzVjmCE/UIOYVcampHqATCPQQRd79/smo22mCnoMim', '2026-12-07 03:08:53.56228+00', NULL, '', NULL, '', NULL, '', '', NULL, NULL, '{"provider": "email", "providers": ["email"]}', '{"display_name": "kiethtt", "email_verified": true}', NULL, '2026-12-07 03:08:53.538552+00', '2026-12-07 03:08:53.563515+00', NULL, NULL, '', '', NULL, '', 0, NULL, '', NULL, false, NULL, false);


--
-- Data for Name: identities; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

INSERT INTO "auth"."identities" ("provider_id", "user_id", "identity_data", "provider", "last_sign_in_at", "created_at", "updated_at", "id") VALUES
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', '3b1c55f6-e33f-44a8-82f6-31de14b41727', '{"sub": "3b1c55f6-e33f-44a8-82f6-31de14b41727", "email": "kiethtt.105@gmail.com", "email_verified": false, "phone_verified": false}', 'email', '2026-12-06 14:00:44.184396+00', '2026-12-06 14:00:44.184452+00', '2026-12-06 14:00:44.184452+00', 'e4d04fec-3e5a-4373-ad52-dcfc37e21456'),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', '219992a8-2ab1-4686-9a26-e447ee0ed06b', '{"sub": "219992a8-2ab1-4686-9a26-e447ee0ed06b", "email": "kiethtt@mindx.net.vn", "email_verified": false, "phone_verified": false}', 'email', '2026-12-07 03:08:53.556689+00', '2026-12-07 03:08:53.55674+00', '2026-12-07 03:08:53.55674+00', 'e05ad27d-3f60-452e-b860-16845534ef41');


--
-- Data for Name: instances; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: oauth_clients; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: sessions; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

INSERT INTO "auth"."sessions" ("id", "user_id", "created_at", "updated_at", "factor_id", "aal", "not_after", "refreshed_at", "user_agent", "ip", "tag", "oauth_client_id", "refresh_token_hmac_key", "refresh_token_counter", "scopes") VALUES
	('34e116ef-124d-47e0-abcb-5b9b8ed7bdfa', '3b1c55f6-e33f-44a8-82f6-31de14b41727', '2026-12-06 14:46:34.986008+00', '2026-12-06 14:46:34.986008+00', NULL, 'aal1', NULL, NULL, 'node', '44.212.4.7', NULL, NULL, NULL, NULL, NULL),
	('35752b85-987b-44b3-b123-5ca035db9ff4', '3b1c55f6-e33f-44a8-82f6-31de14b41727', '2026-12-07 02:58:22.213523+00', '2026-12-07 02:58:22.213523+00', NULL, 'aal1', NULL, NULL, 'node', '52.201.224.118', NULL, NULL, NULL, NULL, NULL);


--
-- Data for Name: mfa_amr_claims; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

INSERT INTO "auth"."mfa_amr_claims" ("session_id", "created_at", "updated_at", "authentication_method", "id") VALUES
	('34e116ef-124d-47e0-abcb-5b9b8ed7bdfa', '2026-12-06 14:46:35.031243+00', '2026-12-06 14:46:35.031243+00', 'password', '3928672e-890e-4cf4-824b-fec969032096'),
	('35752b85-987b-44b3-b123-5ca035db9ff4', '2026-12-07 02:58:22.2379+00', '2026-12-07 02:58:22.2379+00', 'password', 'ea856904-6d4f-4883-a474-8b041451bfc8');


--
-- Data for Name: mfa_factors; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: mfa_challenges; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: mfa_recovery_code_sets; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: mfa_recovery_codes; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: oauth_authorizations; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: oauth_client_states; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: oauth_consents; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: one_time_tokens; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: refresh_tokens; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

INSERT INTO "auth"."refresh_tokens" ("instance_id", "id", "token", "user_id", "revoked", "created_at", "updated_at", "parent", "session_id") VALUES
	('00000000-0000-0000-0000-000000000000', 1, 'qbjx6i22rxcc', '3b1c55f6-e33f-44a8-82f6-31de14b41727', false, '2026-12-06 14:46:35.012045+00', '2026-12-06 14:46:35.012045+00', NULL, '34e116ef-124d-47e0-abcb-5b9b8ed7bdfa'),
	('00000000-0000-0000-0000-000000000000', 2, '35klc7aqodeh', '3b1c55f6-e33f-44a8-82f6-31de14b41727', false, '2026-12-07 02:58:22.223868+00', '2026-12-07 02:58:22.223868+00', NULL, '35752b85-987b-44b3-b123-5ca035db9ff4');


--
-- Data for Name: sso_providers; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: saml_providers; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: saml_relay_states; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: scim_tokens; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: scim_users; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: sso_domains; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: webauthn_challenges; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: webauthn_credentials; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--



--
-- Data for Name: accounts; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- Data for Name: categories; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO "public"."categories" ("user_id", "t", "p", "c", "seq") OVERRIDING SYSTEM VALUE VALUES
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Trả nợ', 'Trả nợ', 1),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Thu', 'Lương', 'Lương Mindx', 2),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Thu', 'Lương', 'Gia Đình', 3),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Nhà cửa', 'Thuê nhà', 4),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Ăn uống', 'Drink', 5),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Ăn uống', 'Ăn trưa', 6),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Ăn uống', 'Ăn tối', 7),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Thu', 'Lương', 'Grab', 8),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Đi lại', 'Xăng xe', 9),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Mua sắm', 'Shopee', 10),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Đi lại', 'Gửi xe', 11),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Ăn uống', 'Ăn vặt', 12),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Mua sắm', 'Đồ điện tử, công nghệ', 13),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Thu', 'Thu khác', 'Thu khác', 14),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Đi lại', 'Taxi/Grab/xe buýt', 15),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Sức khỏe', 'Hair', 16),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Mua sắm', 'Tạp Hóa', 17),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Sức khỏe', 'Pharmacity', 18),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Mua sắm', 'Đi chợ/siêu thị', 19),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Mua sắm', 'Vé số', 20),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Thu', 'Lương', 'Tip Grab', 21),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Ăn uống', 'Ăn sáng', 22),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Mua sắm', 'Tiktok', 23),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Thu', 'Đầu tư & lãi', 'Tiền Lãi', 24),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Ăn uống', 'Ăn khuya', 25),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Cân Đối', 'Điều Chỉnh Số Dư', 26),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Thu', 'Cân Đối', 'Điều Chỉnh Số Dư', 27),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Đi lại', 'Sữa Xe', 28),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Giải trí', 'Xem Phim', 29),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Giải trí', 'Khác', 30),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Giải trí', 'Du lịch', 31),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Hiếu hỉ', 'Sinh Nhật', 32),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Hiếu hỉ', 'Hiếu Hỉ', 33),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Hiếu hỉ', 'PS', 34),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Học tập', 'Học phí', 35),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Khác', 'Chi khác', 36),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Liên lạc', 'Card ĐT', 37),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Liên lạc', 'CCIC', 38),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Liên lạc', 'iCloud', 39),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Mua sắm', 'Shop', 40),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Nhà cửa', 'Internet, truyền hình', 41),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Nhà cửa', 'Nước', 42),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Nhà cửa', 'Gas', 43),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Nhà cửa', 'Sửa chữa nhà cửa', 44),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Nhà cửa', 'Điện', 45),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Nhà cửa', 'Đồ dùng gia đình', 46),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Thu', 'Quà tặng', 'Được cho, tặng', 47),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Sức khỏe', 'Khám bệnh', 48),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Sức khỏe', 'Thể thao', 49),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Thu', 'Thưởng', 'Thưởng, hoa hồng', 50),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Tiết Kiệm', 'Tiết Kiệm', 51);


--
-- Data for Name: cfg; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- Data for Name: limits; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- Data for Name: login_events; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO "public"."login_events" ("id", "user_id", "ok", "method", "ip", "device", "cleared", "created_at", "hidden") OVERRIDING SYSTEM VALUE VALUES
	(1, '3b1c55f6-e33f-44a8-82f6-31de14b41727', true, 'Mật khẩu', '171.239.164.227', 'Chrome · Windows', false, '2026-12-07 02:58:23.396062+00', false),
	(2, NULL, true, 'Đăng ký', '171.239.164.227', 'Chrome · Windows', false, '2026-12-07 02:59:24.191231+00', false),
	(4, NULL, true, 'Đăng ký', '171.239.164.227', 'Chrome · Windows', false, '2026-12-07 03:08:27.639345+00', false),
	(5, NULL, true, 'Đăng ký', '171.239.164.227', 'Chrome · Windows', false, '2026-12-07 03:08:52.63945+00', false),
	(6, '219992a8-2ab1-4686-9a26-e447ee0ed06b', true, 'Tạo tài khoản', '171.239.164.227', 'Chrome · Windows', false, '2026-12-07 03:08:55.189046+00', false);


--
-- Data for Name: passkeys; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- Data for Name: profiles; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO "public"."profiles" ("user_id", "rev", "sess", "created_at", "is_admin", "revoked_at", "display_name") VALUES
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 1, NULL, '2026-12-06 14:46:39.723495+00', true, 0, 'Huỳnh Trần Tuấn Kiệt'),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 1, NULL, '2026-12-07 03:08:54.387561+00', false, 0, 'kiethtt');


--
-- Data for Name: props; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO "public"."props" ("k", "v", "t") VALUES
	('LH_OK', '[{"t":1796568395214,"ip":"171.239.164.227","d":"Chrome · Windows","m":"Mật khẩu","ok":1}]', 0),
	('tg_stc:tgd:b900371a49facdd8f2d4341da4a88809b5761a7a', '1', 1796568498038);


--
-- Data for Name: settings; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- Data for Name: tg_dedupe; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- Data for Name: tg_settings; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- Data for Name: transactions; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- Data for Name: trash; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- Data for Name: trusted_devices; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- Data for Name: webauthn_challenges; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO "public"."webauthn_challenges" ("challenge", "user_id", "kind", "expires_at") VALUES
	('aKdxeZWqTDiZxvYxG4gbZjpGkoIcZqhXmA2ldf4qK8M', NULL, 'get', '2026-12-07 03:09:12.184606+00');


--
-- Data for Name: buckets; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--

INSERT INTO "storage"."buckets" ("id", "name", "owner", "created_at", "updated_at", "public", "avif_autodetection", "file_size_limit", "allowed_mime_types", "owner_id", "type", "versioning_status", "lifecycle_configuration", "lifecycle_configuration_generation") VALUES
	('receipts', 'receipts', NULL, '2026-12-06 13:59:15.743388+00', '2026-12-06 13:59:15.743388+00', false, false, 10485760, '{image/jpeg,image/png,image/webp}', NULL, 'STANDARD', 'DISABLED', NULL, NULL),
	('backups', 'backups', NULL, '2026-12-06 14:18:11.499074+00', '2026-12-06 14:18:11.499074+00', false, false, NULL, NULL, NULL, 'STANDARD', 'DISABLED', NULL, NULL);


--
-- Data for Name: bucket_lifecycle_states; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--



--
-- Data for Name: buckets_analytics; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--



--
-- Data for Name: buckets_vectors; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--



--
-- Data for Name: lifecycle_abandoned_artifacts; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--



--
-- Data for Name: objects; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--



--
-- Data for Name: s3_multipart_uploads; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--



--
-- Data for Name: s3_multipart_uploads_parts; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--



--
-- Data for Name: vector_indexes; Type: TABLE DATA; Schema: storage; Owner: supabase_storage_admin
--



--
-- Name: refresh_tokens_id_seq; Type: SEQUENCE SET; Schema: auth; Owner: supabase_auth_admin
--

SELECT pg_catalog.setval('"auth"."refresh_tokens_id_seq"', 2, true);


--
-- Name: accounts_seq_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('"public"."accounts_seq_seq"', 1, false);


--
-- Name: categories_seq_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('"public"."categories_seq_seq"', 51, true);


--
-- Name: limits_seq_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('"public"."limits_seq_seq"', 1, false);


--
-- Name: login_events_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('"public"."login_events_id_seq"', 6, true);


--
-- Name: transactions_seq_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('"public"."transactions_seq_seq"', 1, false);


--
-- Name: trash_seq_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('"public"."trash_seq_seq"', 1, false);


--
-- PostgreSQL database dump complete
--

-- \unrestrict QqaCvmRFPoZjalEdNpdznsGagdlKnqiNrgqRm1mch1OhZo0V4HhIA5z15Clxt0N

RESET ALL;
