SET session_replication_role = replica;

--
-- PostgreSQL database dump
--

-- \restrict Sr3iIv8fSsFcHLxsWn9ybIfwffFILF84tLOQfZZuaUxdwLmN3uQpnfPAFtzQaTx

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
	('00000000-0000-0000-0000-000000000000', '33c0ddfe-a633-48ff-a76f-58f5924a053f', 'authenticated', 'authenticated', 'kiethtt01@mindx.net.vn', '$2a$10$v3WBNvq5o3sWuO1LvV3OxOcA41H0tyjoXc5vNzHndT1n7cLjgbPXW', '2026-12-07 04:24:14.014537+00', NULL, '', NULL, '', NULL, '', '', NULL, NULL, '{"provider": "email", "providers": ["email"]}', '{"display_name": "kiethtt01", "email_verified": true}', NULL, '2026-12-07 04:24:13.979726+00', '2026-12-07 04:24:14.015526+00', NULL, NULL, '', '', NULL, '', 0, NULL, '', NULL, false, NULL, false),
	('00000000-0000-0000-0000-000000000000', '219992a8-2ab1-4686-9a26-e447ee0ed06b', 'authenticated', 'authenticated', 'kiethtt@mindx.net.vn', '$2a$10$8X1nUzomkItxzVjmCE/UIOYVcampHqATCPQQRd79/smo22mCnoMim', '2026-12-07 03:08:53.56228+00', NULL, '', NULL, '', NULL, '', '', NULL, NULL, '{"provider": "email", "providers": ["email"]}', '{"display_name": "kiethtt", "email_verified": true}', NULL, '2026-12-07 03:08:53.538552+00', '2026-12-07 03:08:53.563515+00', NULL, NULL, '', '', NULL, '', 0, NULL, '', NULL, false, NULL, false),
	('00000000-0000-0000-0000-000000000000', '3b1c55f6-e33f-44a8-82f6-31de14b41727', 'authenticated', 'authenticated', 'kiethtt.105@gmail.com', '$2a$10$3.BgPI64icnXGxjQpMgWPefnkmdLTCYEiEIBLhW5MlxX5NGe81BeW', '2026-12-06 14:00:44.189298+00', NULL, '', NULL, '', '2026-12-07 04:08:54.960106+00', '', '', NULL, '2026-12-07 04:09:16.844627+00', '{"provider": "email", "providers": ["email"]}', '{"email_verified": true}', NULL, '2026-12-06 14:00:44.173461+00', '2026-12-07 04:09:16.850373+00', NULL, NULL, '', '', NULL, '', 0, NULL, '', NULL, false, NULL, false);


--
-- Data for Name: identities; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

INSERT INTO "auth"."identities" ("provider_id", "user_id", "identity_data", "provider", "last_sign_in_at", "created_at", "updated_at", "id") VALUES
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', '3b1c55f6-e33f-44a8-82f6-31de14b41727', '{"sub": "3b1c55f6-e33f-44a8-82f6-31de14b41727", "email": "kiethtt.105@gmail.com", "email_verified": false, "phone_verified": false}', 'email', '2026-12-06 14:00:44.184396+00', '2026-12-06 14:00:44.184452+00', '2026-12-06 14:00:44.184452+00', 'e4d04fec-3e5a-4373-ad52-dcfc37e21456'),
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', '219992a8-2ab1-4686-9a26-e447ee0ed06b', '{"sub": "219992a8-2ab1-4686-9a26-e447ee0ed06b", "email": "kiethtt@mindx.net.vn", "email_verified": false, "phone_verified": false}', 'email', '2026-12-07 03:08:53.556689+00', '2026-12-07 03:08:53.55674+00', '2026-12-07 03:08:53.55674+00', 'e05ad27d-3f60-452e-b860-16845534ef41'),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', '33c0ddfe-a633-48ff-a76f-58f5924a053f', '{"sub": "33c0ddfe-a633-48ff-a76f-58f5924a053f", "email": "kiethtt01@mindx.net.vn", "email_verified": false, "phone_verified": false}', 'email', '2026-12-07 04:24:14.006702+00', '2026-12-07 04:24:14.006763+00', '2026-12-07 04:24:14.006763+00', 'd68e18eb-9e0d-4728-9552-749b489e5da0');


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
	('35752b85-987b-44b3-b123-5ca035db9ff4', '3b1c55f6-e33f-44a8-82f6-31de14b41727', '2026-12-07 02:58:22.213523+00', '2026-12-07 02:58:22.213523+00', NULL, 'aal1', NULL, NULL, 'node', '52.201.224.118', NULL, NULL, NULL, NULL, NULL),
	('b5da1718-8969-4353-85bb-a2d96c93fdfe', '3b1c55f6-e33f-44a8-82f6-31de14b41727', '2026-12-07 04:02:23.674124+00', '2026-12-07 04:02:23.674124+00', NULL, 'aal1', NULL, NULL, 'node', '52.54.214.235', NULL, NULL, NULL, NULL, NULL),
	('8942b602-fcd9-4d02-ac5d-6c75fef2a13a', '3b1c55f6-e33f-44a8-82f6-31de14b41727', '2026-12-07 04:03:26.874615+00', '2026-12-07 04:03:26.874615+00', NULL, 'aal1', NULL, NULL, 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.3 Mobile/15E148 Safari/604.1', '171.239.164.227', NULL, NULL, NULL, NULL, NULL),
	('59216191-9060-4e93-af0d-009d98501653', '3b1c55f6-e33f-44a8-82f6-31de14b41727', '2026-12-07 04:09:16.844737+00', '2026-12-07 04:09:16.844737+00', NULL, 'aal1', NULL, NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/156.0.0.0 Safari/537.36', '171.239.164.227', NULL, NULL, NULL, NULL, NULL);


--
-- Data for Name: mfa_amr_claims; Type: TABLE DATA; Schema: auth; Owner: supabase_auth_admin
--

INSERT INTO "auth"."mfa_amr_claims" ("session_id", "created_at", "updated_at", "authentication_method", "id") VALUES
	('34e116ef-124d-47e0-abcb-5b9b8ed7bdfa', '2026-12-06 14:46:35.031243+00', '2026-12-06 14:46:35.031243+00', 'password', '3928672e-890e-4cf4-824b-fec969032096'),
	('35752b85-987b-44b3-b123-5ca035db9ff4', '2026-12-07 02:58:22.2379+00', '2026-12-07 02:58:22.2379+00', 'password', 'ea856904-6d4f-4883-a474-8b041451bfc8'),
	('b5da1718-8969-4353-85bb-a2d96c93fdfe', '2026-12-07 04:02:23.707306+00', '2026-12-07 04:02:23.707306+00', 'password', 'fbfccdc2-3a76-45b3-9d4b-d46de4f5cfa9'),
	('8942b602-fcd9-4d02-ac5d-6c75fef2a13a', '2026-12-07 04:03:26.878792+00', '2026-12-07 04:03:26.878792+00', 'otp', '61f3b51a-593c-48b7-89f5-21334d2505ce'),
	('59216191-9060-4e93-af0d-009d98501653', '2026-12-07 04:09:16.851023+00', '2026-12-07 04:09:16.851023+00', 'otp', '568b7545-f3ce-47bc-9649-9f353a6d1dec');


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
	('00000000-0000-0000-0000-000000000000', 2, '35klc7aqodeh', '3b1c55f6-e33f-44a8-82f6-31de14b41727', false, '2026-12-07 02:58:22.223868+00', '2026-12-07 02:58:22.223868+00', NULL, '35752b85-987b-44b3-b123-5ca035db9ff4'),
	('00000000-0000-0000-0000-000000000000', 3, 'xl25b3cwlmwd', '3b1c55f6-e33f-44a8-82f6-31de14b41727', false, '2026-12-07 04:02:23.691731+00', '2026-12-07 04:02:23.691731+00', NULL, 'b5da1718-8969-4353-85bb-a2d96c93fdfe'),
	('00000000-0000-0000-0000-000000000000', 4, 'ksn2xhdkiekt', '3b1c55f6-e33f-44a8-82f6-31de14b41727', false, '2026-12-07 04:03:26.876069+00', '2026-12-07 04:03:26.876069+00', NULL, '8942b602-fcd9-4d02-ac5d-6c75fef2a13a'),
	('00000000-0000-0000-0000-000000000000', 5, 'phbzzqxedxro', '3b1c55f6-e33f-44a8-82f6-31de14b41727', false, '2026-12-07 04:09:16.846491+00', '2026-12-07 04:09:16.846491+00', NULL, '59216191-9060-4e93-af0d-009d98501653');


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

INSERT INTO "public"."accounts" ("user_id", "name", "type", "open_bal", "skip", "seq") OVERRIDING SYSTEM VALUE VALUES
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Tiền mặt', 'Tiền mặt', 0, false, 1),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Tiền mặt', 'Tiền mặt', 0, false, 2),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Vietcombank', 'Ngân hàng', 0, false, 3),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MoMo', 'Tiết kiệm', 0, false, 4),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Grab', 'Ví điện tử', 0, false, 5),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Ví Tạm', 'Giữ Hộ', 0, true, 6),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Tiền mặt', 'Tiền mặt', 0, false, 7);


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
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'Chi', 'Tiết Kiệm', 'Tiết Kiệm', 51),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Trả nợ', 'Trả nợ', 52),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Thu', 'Lương', 'Lương Mindx', 53),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Thu', 'Lương', 'Gia Đình', 54),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Nhà cửa', 'Thuê nhà', 55),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Ăn uống', 'Drink', 56),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Ăn uống', 'Ăn trưa', 57),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Ăn uống', 'Ăn tối', 58),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Thu', 'Lương', 'Grab', 59),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Đi lại', 'Xăng xe', 60),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Mua sắm', 'Shopee', 61),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Đi lại', 'Gửi xe', 62),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Ăn uống', 'Ăn vặt', 63),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Mua sắm', 'Đồ điện tử, công nghệ', 64),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Thu', 'Thu khác', 'Thu khác', 65),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Đi lại', 'Taxi/Grab/xe buýt', 66),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Sức khỏe', 'Hair', 67),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Mua sắm', 'Tạp Hóa', 68),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Sức khỏe', 'Pharmacity', 69),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Mua sắm', 'Đi chợ/siêu thị', 70),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Mua sắm', 'Vé số', 71),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Thu', 'Lương', 'Tip Grab', 72),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Ăn uống', 'Ăn sáng', 73),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Mua sắm', 'Tiktok', 74),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Thu', 'Đầu tư & lãi', 'Tiền Lãi', 75),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Ăn uống', 'Ăn khuya', 76),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Cân Đối', 'Điều Chỉnh Số Dư', 77),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Thu', 'Cân Đối', 'Điều Chỉnh Số Dư', 78),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Đi lại', 'Sữa Xe', 79),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Giải trí', 'Xem Phim', 80),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Giải trí', 'Khác', 81),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Giải trí', 'Du lịch', 82),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Hiếu hỉ', 'Sinh Nhật', 83),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Hiếu hỉ', 'Hiếu Hỉ', 84),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Hiếu hỉ', 'PS', 85),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Học tập', 'Học phí', 86),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Khác', 'Chi khác', 87),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Liên lạc', 'Card ĐT', 88),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Liên lạc', 'CCIC', 89),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Liên lạc', 'iCloud', 90),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Mua sắm', 'Shop', 91),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Nhà cửa', 'Internet, truyền hình', 92),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Nhà cửa', 'Nước', 93),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Nhà cửa', 'Gas', 94),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Nhà cửa', 'Sửa chữa nhà cửa', 95),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Nhà cửa', 'Điện', 96),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Nhà cửa', 'Đồ dùng gia đình', 97),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Thu', 'Quà tặng', 'Được cho, tặng', 98),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Sức khỏe', 'Khám bệnh', 99),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Sức khỏe', 'Thể thao', 100),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Thu', 'Thưởng', 'Thưởng, hoa hồng', 101),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Chi', 'Tiết Kiệm', 'Tiết Kiệm', 102),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Trả nợ', 'Trả nợ', 103),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Thu', 'Lương', 'Lương Mindx', 104),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Thu', 'Lương', 'Gia Đình', 105),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Nhà cửa', 'Thuê nhà', 106),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Ăn uống', 'Drink', 107),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Ăn uống', 'Ăn trưa', 108),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Ăn uống', 'Ăn tối', 109),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Thu', 'Lương', 'Grab', 110),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Đi lại', 'Xăng xe', 111),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Mua sắm', 'Shopee', 112),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Đi lại', 'Gửi xe', 113),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Ăn uống', 'Ăn vặt', 114),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Mua sắm', 'Đồ điện tử, công nghệ', 115),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Thu', 'Thu khác', 'Thu khác', 116),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Đi lại', 'Taxi/Grab/xe buýt', 117),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Sức khỏe', 'Hair', 118),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Mua sắm', 'Tạp Hóa', 119),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Sức khỏe', 'Pharmacity', 120),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Mua sắm', 'Đi chợ/siêu thị', 121),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Mua sắm', 'Vé số', 122),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Thu', 'Lương', 'Tip Grab', 123),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Ăn uống', 'Ăn sáng', 124),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Mua sắm', 'Tiktok', 125),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Thu', 'Đầu tư & lãi', 'Tiền Lãi', 126),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Ăn uống', 'Ăn khuya', 127),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Cân Đối', 'Điều Chỉnh Số Dư', 128),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Thu', 'Cân Đối', 'Điều Chỉnh Số Dư', 129),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Đi lại', 'Sữa Xe', 130),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Giải trí', 'Xem Phim', 131),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Giải trí', 'Khác', 132),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Giải trí', 'Du lịch', 133),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Hiếu hỉ', 'Sinh Nhật', 134),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Hiếu hỉ', 'Hiếu Hỉ', 135),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Hiếu hỉ', 'PS', 136),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Học tập', 'Học phí', 137),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Khác', 'Chi khác', 138),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Liên lạc', 'Card ĐT', 139),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Liên lạc', 'CCIC', 140),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Liên lạc', 'iCloud', 141),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Mua sắm', 'Shop', 142),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Nhà cửa', 'Internet, truyền hình', 143),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Nhà cửa', 'Nước', 144),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Nhà cửa', 'Gas', 145),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Nhà cửa', 'Sửa chữa nhà cửa', 146),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Nhà cửa', 'Điện', 147),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Nhà cửa', 'Đồ dùng gia đình', 148),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Thu', 'Quà tặng', 'Được cho, tặng', 149),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Sức khỏe', 'Khám bệnh', 150),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Sức khỏe', 'Thể thao', 151),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Thu', 'Thưởng', 'Thưởng, hoa hồng', 152),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 'Chi', 'Tiết Kiệm', 'Tiết Kiệm', 153);


--
-- Data for Name: cfg; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO "public"."cfg" ("user_id", "k", "t", "v") VALUES
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'theme', 1796616159665, 'dark');


--
-- Data for Name: limits; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO "public"."limits" ("user_id", "per", "cat", "v", "seq") OVERRIDING SYSTEM VALUE VALUES
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Ngày', 'Ăn uống', 60000, 1),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Tháng', 'Nhà cửa', 1500000, 2),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Tháng', 'Ăn uống', 2000000, 3),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Tháng', 'Mua sắm', 300000, 4),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Tháng', 'Liên lạc', 150000, 5),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Tháng', 'Đi lại', 500000, 6);


--
-- Data for Name: login_events; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO "public"."login_events" ("id", "user_id", "ok", "method", "ip", "device", "cleared", "created_at", "hidden") OVERRIDING SYSTEM VALUE VALUES
	(1, '3b1c55f6-e33f-44a8-82f6-31de14b41727', true, 'Mật khẩu', '171.239.164.227', 'Chrome · Windows', false, '2026-12-07 02:58:23.396062+00', false),
	(2, NULL, true, 'Đăng ký', '171.239.164.227', 'Chrome · Windows', false, '2026-12-07 02:59:24.191231+00', false),
	(4, NULL, true, 'Đăng ký', '171.239.164.227', 'Chrome · Windows', false, '2026-12-07 03:08:27.639345+00', false),
	(5, NULL, true, 'Đăng ký', '171.239.164.227', 'Chrome · Windows', false, '2026-12-07 03:08:52.63945+00', false),
	(6, '219992a8-2ab1-4686-9a26-e447ee0ed06b', true, 'Tạo tài khoản', '171.239.164.227', 'Chrome · Windows', false, '2026-12-07 03:08:55.189046+00', false),
	(7, '3b1c55f6-e33f-44a8-82f6-31de14b41727', true, 'Mật khẩu', '171.239.164.227', 'Chrome · Windows', false, '2026-12-07 04:02:24.257678+00', false),
	(8, NULL, true, 'Đăng ký', '171.239.164.227', 'Chrome · Windows', false, '2026-12-07 04:24:12.971309+00', false),
	(9, '33c0ddfe-a633-48ff-a76f-58f5924a053f', true, 'Tạo tài khoản', '171.239.164.227', 'Chrome · Windows', false, '2026-12-07 04:24:15.687529+00', false);


--
-- Data for Name: passkeys; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO "public"."passkeys" ("user_id", "cred_id", "public_key", "alg", "counter", "name", "created_at", "last_used") VALUES
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 'BNX2rCBG1TfIy_JzboVQ4n3JW_mfFFiLFrVDTgQ50QI', 'MFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEL3o3bGCpHsgr0Z2noRLhTcSULJyDmgcMRAWsI541X55V-GZUqfCKsByNvwImlydGdYaTqPevHhfUzVFYD6uX4A', -7, 0, 'Chrome · Windows', '2026-12-07 03:54:27.152052+00', NULL);


--
-- Data for Name: password_resets; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- Data for Name: profiles; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO "public"."profiles" ("user_id", "rev", "sess", "created_at", "is_admin", "revoked_at", "display_name") VALUES
	('219992a8-2ab1-4686-9a26-e447ee0ed06b', 2, NULL, '2026-12-07 03:08:54.387561+00', false, 0, 'kiethtt'),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 2, NULL, '2026-12-06 14:46:39.723495+00', true, 0, 'Huỳnh Trần Tuấn Kiệt'),
	('33c0ddfe-a633-48ff-a76f-58f5924a053f', 2, NULL, '2026-12-07 04:24:14.831926+00', false, 0, 'kiethtt01');


--
-- Data for Name: props; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO "public"."props" ("k", "v", "t") VALUES
	('LH_OK', '[{"t":1796568395214,"ip":"171.239.164.227","d":"Chrome · Windows","m":"Mật khẩu","ok":1}]', 0),
	('tg_stc:tgd:b900371a49facdd8f2d4341da4a88809b5761a7a', '1', 1796568498038);


--
-- Data for Name: settings; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO "public"."settings" ("user_id", "key", "value", "t") VALUES
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'lastAcc', 'Tiền mặt', 1796476757276),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'stcfg', '{"fg":true,"sys":false,"kinds":{"tx":true,"limit":true,"sync":true,"report":false,"remind":true},"rp":{"on":false,"at":"08:00"},"rm":[],"adv":{"max":1,"hist":20,"f":{"date":true,"acc":true,"cat":true,"note":true,"img":true,"bal":true},"quiet":{"on":false,"from":"22:00","to":"06:00"}},"tx":{"acc":"Techcombank","type":"Chi","dup":true,"tol":0},"tg":{"on":true,"retry":true,"pfx":"","kinds":{"tx":true,"sync":true,"limit":true,"report":true,"remind":true,"err":true}}}', 1795784817802),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'stcx', '{"rec":[],"debt":[],"card":{},"flt":[]}', 1796290289996),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'goals', '[]', 1795784817802),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'aicon', '{}', 1795784817802),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'theme', 'light', 1796291201889),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'rvpref', '{"type":true,"amount":true,"dt":true,"acc":true,"note":true,"cat":true}', 1796132767305);


--
-- Data for Name: signup_codes; Type: TABLE DATA; Schema: public; Owner: postgres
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

INSERT INTO "public"."transactions" ("user_id", "id", "date", "type", "amount", "acc", "acc_to", "cat", "sub", "note", "at", "seq") OVERRIDING SYSTEM VALUE VALUES
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0001', '2026-09-28', 'Thu', 500000, 'Tiền mặt', '', 'Lương', 'Gia Đình', 'Mẹ', '2026-09-28T07:00:00', 1),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0002', '2026-09-28', 'Thu', 100000, 'Tiền mặt', '', 'Lương', 'Gia Đình', 'Ba', '2026-09-28T07:22:00', 2),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0003', '2026-09-28', 'Chi', 110000, 'Tiền mặt', '', 'Đi lại', 'Xăng xe', 'XĂNG +BƠM XE', '2026-09-28T08:00:00', 3),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0004', '2026-09-28', 'Điều chỉnh', 196000, 'Tiền mặt', '', '', '', 'Điều chỉnh số dư', '2026-09-28T11:27:00', 4),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0005', '2026-09-28', 'Thu', 136285, 'Vietcombank', '', 'Thu khác', 'Thu khác', 'TCB', '2026-09-28T11:28:00', 5),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0006', '2026-09-28', 'Thu', 500000, 'Vietcombank', '', 'Thu khác', 'Thu khác', 'VTD GRAB', '2026-09-28T11:47:00', 6),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0007', '2026-09-28', 'Chi', 25000, 'Tiền mặt', '', 'Ăn uống', 'Ăn tối', 'Xăng', '2026-09-28T19:22:00', 7),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0008', '2026-09-28', 'Chi', 23800, 'Vietcombank', '', 'Mua sắm', 'Đi chợ/siêu thị', 'BHX - Nước Suối', '2026-09-28T19:23:00', 8),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0009', '2026-09-28', 'Điều chỉnh', -145285, 'Vietcombank', '', '', '', 'Điều chỉnh số dư', '2026-09-28T20:34:00', 9),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0010', '2026-09-28', 'Điều chỉnh', -191000, 'Tiền mặt', '', '', '', 'Điều chỉnh số dư', '2026-09-28T20:36:00', 10),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0011', '2026-09-29', 'Chi', 33000, 'Tiền mặt', '', 'Ăn uống', 'Ăn trưa', 'Bún Măng Vịt SPF', '2026-09-29T11:00:00', 11),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0012', '2026-09-29', 'Chi', 20000, 'Vietcombank', '', 'Tiết Kiệm', 'Tiết Kiệm', 'TTT - MOMO', '2026-09-29T11:02:00', 12),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0013', '2026-09-29', 'Chi', 32000, 'Vietcombank', '', 'Ăn uống', 'Ăn tối', 'Cơm Tấm', '2026-09-29T18:43:00', 13),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0014', '2026-09-29', 'Chi', 60000, 'Tiền mặt', '', 'Đi lại', 'Sữa Xe', 'Vá Xe 60K HL3', '2026-09-29T18:44:00', 14),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0015', '2026-09-29', 'Chi', 15000, 'Vietcombank', '', 'Ăn uống', 'Ăn tối', 'Mè Đen', '2026-09-29T23:07:00', 15),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0016', '2026-09-29', 'Chi', 98000, 'Vietcombank', '', 'Mua sắm', 'Đi chợ/siêu thị', 'BHX - Nước Giặt', '2026-09-29T23:08:00', 16),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0017', '2026-09-29', 'Điều chỉnh', 188000, 'Tiền mặt', '', '', '', 'Điều chỉnh số dư', '2026-09-29T23:16:00', 17),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0018', '2026-09-29', 'Điều chỉnh', 228282, 'Vietcombank', '', '', '', 'Điều chỉnh số dư', '2026-09-29T23:17:00', 18),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0019', '2026-09-30', 'Chi', 32000, 'Tiền mặt', '', 'Ăn uống', 'Ăn trưa', 'Bún Chay + Sữa Gạo Lức', '2026-09-30T07:19:00', 19),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0021', '2026-09-30', 'Chi', 5000, 'Tiền mặt', '', 'Đi lại', 'Gửi xe', 'GENACIFIC', '2026-09-30T19:24:00', 20),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0020', '2026-09-30', 'Chi', 32000, 'Tiền mặt', '', 'Ăn uống', 'Ăn tối', 'Cơm Tấm', '2026-09-30T19:24:01', 21),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0022', '2026-09-30', 'Chi', 20000, 'Tiền mặt', '', 'Tiết Kiệm', 'Tiết Kiệm', 'TTT MOMO', '2026-09-30T19:43:00', 22),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0023', '2026-10-01', 'Chi', 25000, 'Tiền mặt', '', 'Ăn uống', 'Ăn sáng', 'Bún Riêu Lòng', '2026-10-01T07:46:00', 23),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0025', '2026-10-01', 'Chi', 5000, 'Tiền mặt', '', 'Đi lại', 'Gửi xe', 'GENACIFIC', '2026-10-01T18:41:00', 24),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0024', '2026-10-01', 'Chi', 30000, 'Tiền mặt', '', 'Ăn uống', 'Ăn tối', 'Cơm Tấm', '2026-10-01T18:41:01', 25),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0026', '2026-10-01', 'Điều chỉnh', -149764, 'Vietcombank', '', '', '', 'Cân đối không xác định', '2026-10-01T22:15:00', 26),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0027', '2026-10-01', 'Chi', 3000, 'Tiền mặt', '', 'Tiết Kiệm', 'Tiết Kiệm', 'CK Túi Thần Tài', '2026-10-01T22:15:00', 27),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0028', '2026-10-02', 'Chi', 30000, 'Tiền mặt', '', 'Ăn uống', 'Ăn trưa', 'Bún Riêu Lòng', '2026-10-02T07:30:00', 28),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0030', '2026-10-02', 'Chi', 25000, 'Tiền mặt', '', 'Ăn uống', 'Ăn tối', 'Hủ Tiếu', '2026-10-02T18:38:00', 29),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0029', '2026-10-02', 'Chi', 5000, 'Tiền mặt', '', 'Đi lại', 'Gửi xe', 'GENACIFIC', '2026-10-02T18:38:01', 30),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0031', '2026-10-02', 'Chi', 20000, 'Tiền mặt', '', 'Mua sắm', 'Shopee', 'Shopeee 261001E3FEN4EV', '2026-10-02T18:39:00', 31),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0032', '2026-10-02', 'Chuyển khoản', 100000, 'Tiền mặt', 'Vietcombank', '', '', 'Điều Chỉnh Số Dư', '2026-10-02T18:42:00', 32),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0033', '2026-10-02', 'Điều chỉnh', -234000, 'Tiền mặt', '', '', '', 'Cân đối không xác định', '2026-10-02T18:43:00', 33),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0034', '2026-10-02', 'Chi', 75000, 'Tiền mặt', '', 'Đi lại', 'Xăng xe', 'Điều Chỉnh Số Dư', '2026-10-02T21:30:00', 34),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0035', '2026-10-02', 'Thu', 174709, 'Vietcombank', '', 'Lương', 'Grab', 'Tip Grab', '2026-10-02T23:55:00', 35),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0036', '2026-10-03', 'Thu', 30462, 'Vietcombank', '', 'Lương', 'Grab', 'GRAB Thưởng Ngọc 02/10/2026', '2026-10-03T00:30:00', 36),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0037', '2026-10-03', 'Chuyển khoản', 310000, 'Vietcombank', 'Tiền mặt', '', '', 'Điều Chỉnh Số Dư', '2026-10-03T00:34:00', 37),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0038', '2026-10-03', 'Điều chỉnh', 5055, 'Vietcombank', '', '', '', 'Cân đối không xác định', '2026-10-03T00:35:00', 38),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0041', '2026-10-03', 'Chi', 12000, 'Vietcombank', '', 'Ăn uống', 'Ăn trưa', 'Sữa Gạo Lức', '2026-10-03T07:00:00', 39),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvb5c04w02g', '2026-10-03', 'Chi', 23000, 'Vietcombank', '', 'Ăn uống', 'Ăn trưa', 'Cơm Chay', '2026-10-03T07:00:00', 40),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0039', '2026-10-03', 'Thu', 2000000, 'Vietcombank', '', 'Lương', 'Gia Đình', 'A Hai - MC', '2026-10-03T12:00:00', 41),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0040', '2026-10-03', 'Chuyển khoản', 200000, 'Tiền mặt', 'Vietcombank', '', '', 'Điều Chỉnh Số Dư', '2026-10-03T12:51:00', 42),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0042', '2026-10-03', 'Chi', 850000, 'Vietcombank', '', 'Mua sắm', 'Đồ điện tử, công nghệ', 'Thay Vỏ Iphone 48 Bà Hom 800K + 50K mời nước', '2026-10-03T19:23:00', 43),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0044', '2026-10-03', 'Chi', 32000, 'Vietcombank', '', 'Ăn uống', 'Ăn tối', 'Cơm Gà ', '2026-10-03T21:55:00', 44),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0043', '2026-10-03', 'Chi', 30000, 'Vietcombank', '', 'Ăn uống', 'Ăn tối', 'Trà Sữa', '2026-10-03T22:55:01', 45),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0045', '2026-10-04', 'Thu', 1800000, 'Vietcombank', '', 'Lương', 'Gia Đình', 'Ba', '2026-10-04T07:11:00', 46),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0046', '2026-10-04', 'Chi', 23000, 'Vietcombank', '', 'Tiết Kiệm', 'Tiết Kiệm', 'CK Túi Thần Tài', '2026-10-04T07:16:00', 47),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0047', '2026-10-04', 'Điều chỉnh', 21654, 'Vietcombank', '', '', '', 'Cân đối không xác định', '2026-10-04T07:24:00', 48),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0048', '2026-10-04', 'Chi', 80481, 'Vietcombank', '', 'Tiết Kiệm', 'Tiết Kiệm', 'CK Túi Thần Tài', '2026-10-04T07:28:00', 49),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0049', '2026-10-04', 'Điều chỉnh', -33510, 'Vietcombank', '', '', '', 'Cân đối không xác định', '2026-10-04T08:10:00', 50),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0050', '2026-10-04', 'Chi', 20000, 'Vietcombank', '', 'Hiếu hỉ', 'PS', 'Biếu | Hàng Rong', '2026-10-04T12:24:00', 51),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0051', '2026-10-04', 'Chi', 23000, 'Vietcombank', '', 'Tiết Kiệm', 'Tiết Kiệm', 'CK Túi Thần Tài', '2026-10-04T12:41:00', 52),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0052', '2026-10-04', 'Thu', 290996, 'Vietcombank', '', 'Lương', 'Lương Mindx', 'Lương Grab + Tip 3K', '2026-10-04T16:23:00', 53),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0053', '2026-10-04', 'Chuyển khoản', 1357000, 'Vietcombank', 'Tiền mặt', '', '', 'Điều Chỉnh Số Dư', '2026-10-04T16:35:00', 54),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0054', '2026-10-04', 'Điều chỉnh', 58082, 'Vietcombank', '', '', '', 'Cân đối không xác định', '2026-10-04T16:37:00', 55),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0055', '2026-10-04', 'Điều chỉnh', 258000, 'Tiền mặt', '', '', '', 'Cân đối không xác định', '2026-10-04T16:39:00', 56),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0056', '2026-10-04', 'Chi', 11490, 'Vietcombank', '', 'Tiết Kiệm', 'Tiết Kiệm', 'CK Túi Thần Tài', '2026-10-04T16:52:00', 57),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0057', '2026-10-04', 'Chi', 118000, 'Tiền mặt', '', 'Đi lại', 'Xăng xe', 'Xăng 108 + 10k', '2026-10-04T20:54:00', 58),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0058', '2026-10-04', 'Chi', 20000, 'Tiền mặt', '', 'Mua sắm', 'Đi chợ/siêu thị', 'Tạp Hóa', '2026-10-04T20:55:00', 59),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0059', '2026-10-04', 'Thu', 1500000, 'Ví Tạm', '', 'Thu khác', 'Thu khác', 'BTA06 - LONG', '2026-10-04T23:33:00', 60),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0060', '2026-10-05', 'Chi', 15000, 'Tiền mặt', '', 'Đi lại', 'Gửi xe', 'TT Truyền Máu Chợ Rẫy', '2026-10-05T08:14:00', 61),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0061', '2026-10-05', 'Chi', 20000, 'Tiền mặt', '', 'Ăn uống', 'Ăn trưa', 'Bánh Mì Chả Cá', '2026-10-05T11:36:00', 62),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0062', '2026-10-05', 'Chi', 11000, 'Tiền mặt', '', 'Ăn uống', 'Ăn vặt', 'Kinh Đô 711 - BV Chợ Rẫy', '2026-10-05T11:37:00', 63),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0063', '2026-10-05', 'Thu', 1400000, 'Ví Tạm', '', 'Thu khác', 'Thu khác', 'BTA06 - BẢO', '2026-10-05T14:33:00', 64),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0064', '2026-10-05', 'Chi', 20000, 'Vietcombank', '', 'Mua sắm', 'Vé số', 'Vietlot', '2026-10-05T16:39:00', 65),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0065', '2026-10-05', 'Chi', 5000, 'Tiền mặt', '', 'Đi lại', 'Gửi xe', 'GENACIFIC', '2026-10-05T16:40:00', 66),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0066', '2026-10-05', 'Thu', 34475, 'Vietcombank', '', 'Lương', 'Grab', 'GRAB Thưởng Ngọc 04/10/2026', '2026-10-05T18:41:00', 67),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0067', '2026-10-05', 'Chi', 25000, 'Tiền mặt', '', 'Ăn uống', 'Ăn tối', 'Hủ Tiếu', '2026-10-05T19:49:00', 68),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0068', '2026-10-06', 'Thu', 1000000, 'Vietcombank', '', 'Thu khác', 'Thu khác', 'Vay Duy Khôi', '2026-10-06T08:22:00', 69),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0069', '2026-10-06', 'Chi', 2130000, 'Vietcombank', '', 'Trả nợ', 'Trả nợ', 'Trả nợ F88', '2026-10-06T08:23:00', 70),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0070', '2026-10-06', 'Chi', 30000, 'Tiền mặt', '', 'Ăn uống', 'Ăn tối', 'Cơm Tấm', '2026-10-06T21:00:00', 71),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvc2srdz05f', '2026-10-06', 'Chi', 15000, 'Tiền mặt', '', 'Ăn uống', 'Ăn tối', 'Sữa Đậu Đen', '2026-10-06T21:00:00', 72),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0072', '2026-10-06', 'Chi', 25000, 'Tiền mặt', '', 'Ăn uống', 'Ăn sáng', 'Bún Riêu Lòng', '2026-10-06T21:27:00', 73),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0071', '2026-10-06', 'Chi', 5000, 'Tiền mặt', '', 'Đi lại', 'Gửi xe', 'GENACIFIC', '2026-10-06T21:27:01', 74),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0073', '2026-10-06', 'Chi', 30000, 'Vietcombank', '', 'Tiết Kiệm', 'Tiết Kiệm', 'CK Túi Thần Tài', '2026-10-06T21:28:00', 75),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0074', '2026-10-07', 'Chi', 40000, 'Tiền mặt', '', 'Ăn uống', 'Ăn trưa', 'Bún Bò', '2026-10-07T16:41:00', 76),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0075', '2026-10-07', 'Chi', 5000, 'Tiền mặt', '', 'Đi lại', 'Gửi xe', 'GENACIFIC', '2026-10-07T16:42:00', 77),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0076', '2026-10-07', 'Chi', 20000, 'Vietcombank', '', 'Tiết Kiệm', 'Tiết Kiệm', 'CK Túi Thần Tài', '2026-10-07T16:45:00', 78),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0077', '2026-10-07', 'Chuyển khoản', 1090000, 'Tiền mặt', 'Vietcombank', '', '', 'Điều Chỉnh Số Dư', '2026-10-07T16:47:00', 79),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0078', '2026-10-07', 'Chi', 26897, 'Vietcombank', '', 'Tiết Kiệm', 'Tiết Kiệm', 'CK Túi Thần Tài
https://drive.google.com/file/d/1Pd76_KJG4UpatTjM4MVJQq4CvEE9wSv5/view', '2026-10-07T16:53:00', 80),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0079', '2026-10-07', 'Chi', 30000, 'Tiền mặt', '', 'Ăn uống', 'Ăn tối', 'Mì Hoành Thánh', '2026-10-07T21:04:00', 81),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0080', '2026-10-07', 'Thu', 300000, 'Tiền mặt', '', 'Lương', 'Gia Đình', 'Ba', '2026-10-07T23:19:00', 82),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv22hlk10yj', '2026-10-07', 'Chi', 4397500, 'Ví Tạm', '', 'Nhà cửa', 'Thuê nhà', 'TRọ BTa06-303
https://drive.google.com/file/d/1dZlIx6LUw6oPQ1HxOjhnRRXluu37MFio/view', '2026-10-10T14:23:08', 83),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0081', '2026-10-08', 'Chi', 30000, 'Tiền mặt', '', 'Ăn uống', 'Ăn sáng', 'Xôi Mặn + Bánh Da Lợn', '2026-10-08T09:06:00', 84),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0082', '2026-10-08', 'Chi', 79000, 'Vietcombank', '', 'Ăn uống', 'Ăn trưa', 'Mindx - Tô Ký Lẩu', '2026-10-08T12:00:00', 85),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0083', '2026-10-08', 'Thu', 1500000, 'Ví Tạm', '', 'Thu khác', 'Thu khác', 'BTA06 - TUYÊN', '2026-10-08T21:55:00', 86),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0084', '2026-10-08', 'Chi', 1498000, 'Vietcombank', '', 'Nhà cửa', 'Thuê nhà', 'TRọ BTa06-303
https://drive.google.com/file/d/1VWCH6GZROgG28urBdY6Mrp3b70_iphFw/view
https://drive.google.com/file/d/1nwnNitByKgVssGnPK06XcO41ujdBeP4Q/view', '2026-10-08T21:56:00', 87),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0085', '2026-10-08', 'Chi', 5000, 'Tiền mặt', '', 'Đi lại', 'Gửi xe', 'GENACIFIC', '2026-10-08T22:00:00', 88),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0086', '2026-10-09', 'Chi', 30000, 'Vietcombank', '', 'Ăn uống', 'Ăn tối', 'Cơm Tấm', '2026-10-09T18:37:00', 89),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0088', '2026-10-09', 'Chi', 5000, 'Tiền mặt', '', 'Đi lại', 'Gửi xe', 'GENACIFIC', '2026-10-09T18:38:00', 90),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0089', '2026-10-09', 'Thu', 300000, 'Vietcombank', '', 'Lương', 'Gia Đình', 'Ba', '2026-10-09T21:59:00', 91),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0090', '2026-10-09', 'Chuyển khoản', 239000, 'Tiền mặt', 'Vietcombank', '', '', 'Điều Chỉnh Số Dư', '2026-10-09T22:03:00', 92),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv21lwm60s2', '2026-10-10', 'Chi', 33000, 'Vietcombank', '', 'Ăn uống', 'Ăn trưa', 'Bún Măng Vịt SPF', '2026-10-10T13:58:00', 93),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv2bv2el235', '2026-10-10', 'Chuyển khoản', 41000, 'Tiền mặt', 'Grab', '', '', 'Điều Chỉnh Số Dư', '2026-10-10T18:45:00', 94),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv2bv2el05p', '2026-10-10', 'Chuyển khoản', 515244, 'Vietcombank', 'MoMo', '', '', 'Điều Chỉnh Số Dư', '2026-10-10T18:45:22', 95),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv2bv2el12i', '2026-10-10', 'Chuyển khoản', 40029, 'Vietcombank', 'Grab', '', '', 'Điều Chỉnh Số Dư', '2026-10-10T18:45:23', 96),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv2bv2el37p', '2026-10-10', 'Điều chỉnh', 268456, 'Grab', '', '', '', 'Cân đối không xác định', '2026-10-10T18:45:25', 97),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv2c4q5n047', '2026-10-10', 'Thu', 200, 'MoMo', '', 'Đầu tư & lãi', 'Tiền Lãi', 'Tiền Lời TTT', '2026-10-10T18:53:27', 98),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv2fdk3z0pg', '2026-10-10', 'Điều chỉnh', -2500, 'Ví Tạm', '', '', '', 'Cân đối không xác định', '2026-10-10T20:23:45', 99),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv2hlbiv029', '2026-10-10', 'Chi', 25000, 'Vietcombank', '', 'Ăn uống', 'Ăn tối', 'Hủ Tiếu
https://drive.google.com/file/d/1XvB9l22OE8CMfj9WZFfZQxEsj_gxPd4b/view
https://drive.google.com/file/d/1meeBwK8BPYFwEukuGYv7Z9_n02fr-5e0/view', '2026-10-10T21:47:00', 100),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvb55a2304r', '2026-10-10', 'Chi', 30000, 'Vietcombank', '', 'Ăn uống', 'Ăn tối', 'Tiền Lời TTT
https://drive.google.com/file/d/1XvB9l22OE8CMfj9WZFfZQxEsj_gxPd4b/view
https://drive.google.com/file/d/1meeBwK8BPYFwEukuGYv7Z9_n02fr-5e0/view', '2026-10-10T22:47:00', 101),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv4njnsy01b', '2026-10-11', 'Thu', 22, 'MoMo', '', 'Đầu tư & lãi', 'Tiền Lãi', 'Tiền Lời TTT', '2026-10-11T04:50:00', 102),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv3f7ks00u4', '2026-10-11', 'Chi', 20000, 'Vietcombank', '', 'Ăn uống', 'Ăn sáng', 'Xôi Ngọt', '2026-10-11T13:06:00', 103),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv3f8efk0d9', '2026-10-11', 'Chi', 111100, 'Vietcombank', '', 'Mua sắm', 'Shopee', 'Shopee ĐÁ THẠCH ANH HỒNG', '2026-10-11T13:07:00', 104),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv3lpfup055', '2026-10-11', 'Chi', 12900, 'Vietcombank', '', 'Mua sắm', 'Tiktok', 'Tiktok Ốp điện thoại', '2026-10-11T16:08:00', 105),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv3wdgig0a8', '2026-10-11', 'Chi', 10000, 'Tiền mặt', '', 'Ăn uống', 'Drink', 'Nước Mía', '2026-10-11T21:07:00', 106),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv3wfjn40g2', '2026-10-11', 'Chi', 100019, 'Vietcombank', '', 'Đi lại', 'Xăng xe', 'Xăng xe', '2026-10-11T21:08:00', 107),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv4nlty30bp', '2026-10-12', 'Thu', 22, 'MoMo', '', 'Đầu tư & lãi', 'Tiền Lãi', 'Tiền Lời TTT', '2026-10-12T05:14:00', 108),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv4np7em0ye', '2026-10-12', 'Điều chỉnh', 1000, 'Tiền mặt', '', '', '', 'Cân đối không xác định', '2026-10-12T09:52:19', 109),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv4np7em1wo', '2026-10-12', 'Điều chỉnh', 500, 'Vietcombank', '', '', '', 'Cân đối không xác định', '2026-10-12T09:52:20', 110),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv4xmy1x0kw', '2026-10-12', 'Thu', 3350000, 'Vietcombank', '', 'Lương', 'Lương Mindx', 'Lương Mindx', '2026-10-12T12:47:00', 111),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv4xtpfw0n8', '2026-10-12', 'Chi', 500000, 'Vietcombank', '', 'Trả nợ', 'Trả nợ', 'KHÔI 1000 (500 HOME + 500 TCB)', '2026-10-12T14:35:00', 112),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv4xt3d105x', '2026-10-12', 'Chi', 520000, 'Vietcombank', '', 'Trả nợ', 'Trả nợ', 'HOMECREDIT', '2026-10-12T14:35:00', 113),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv4xvgot0he', '2026-10-12', 'Chi', 5000, 'Tiền mặt', '', 'Đi lại', 'Gửi xe', 'GENACIFIC', '2026-10-12T18:30:00', 114),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv55q5cn0x', '2026-10-12', 'Chi', 25000, 'Vietcombank', '', 'Ăn uống', 'Ăn tối', 'Hủ Tiếu', '2026-10-12T18:30:00', 115),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv59ziz50ss', '2026-10-12', 'Thu', 20000, 'Tiền mặt', '', 'Thu khác', 'Thu khác', 'Mót Túi Quần ))', '2026-10-12T20:16:00', 116),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv57tgl407f', '2026-10-12', 'Thu', 275000, 'MoMo', '', 'Lương', 'Gia Đình', 'Ba', '2026-10-12T21:21:00', 117),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv5y3mcn0er', '2026-10-13', 'Thu', 56, 'MoMo', '', 'Đầu tư & lãi', 'Tiền Lãi', 'Tiền Lời TTT', '2026-10-13T07:31:00', 118),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv7hdor60zf', '2026-10-13', 'Chi', 33000, 'Vietcombank', '', 'Ăn uống', 'Ăn trưa', 'Bún Măng Vịt SPF', '2026-10-13T12:00:00', 119),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv6mtc7505a', '2026-10-13', 'Chi', 5000, 'Tiền mặt', '', 'Đi lại', 'Gửi xe', 'GENACIFIC', '2026-10-13T18:30:00', 120),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv6mt18o0i', '2026-10-13', 'Chi', 30000, 'MoMo', '', 'Ăn uống', 'Ăn tối', 'Hủ Tiếu', '2026-10-13T18:30:00', 121),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv6mual207j', '2026-10-13', 'Chuyển khoản', 400000, 'Vietcombank', 'Tiền mặt', '', '', 'Rút Tiền Mặt', '2026-10-13T18:45:00', 122),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv7hbvwv0a4', '2026-10-13', 'Chuyển khoản', 10000, 'Vietcombank', 'MoMo', '', '', 'CK Túi Thần Tài', '2026-10-13T20:19:00', 123),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv6pl4iw0ix', '2026-10-13', 'Thu', 623, 'MoMo', '', 'Đầu tư & lãi', 'Tiền Lãi', 'Tiền Lời TTT', '2026-10-13T20:20:00', 124),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv7h349d0sj', '2026-10-14', 'Thu', 83, 'MoMo', '', 'Đầu tư & lãi', 'Tiền Lãi', 'Tiền Lời TTT', '2026-10-14T04:28:00', 125),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv7gxwiz0i', '2026-10-14', 'Chi', 40000, 'Tiền mặt', '', 'Ăn uống', 'Ăn trưa', 'Bún Bò', '2026-10-14T08:00:00', 126),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'MS0087', '2026-10-14', 'Chi', 5000, 'Tiền mặt', '', 'Ăn uống', 'Ăn sáng', 'Bánh Mì Không', '2026-10-14T08:00:00', 127),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv7i66jy0k8', '2026-10-14', 'Chi', 1550000, 'Vietcombank', '', 'Trả nợ', 'Trả nợ', 'MCREDIT 1000725110492891
https://drive.google.com/file/d/1jDDao9ySSkT61E2nh4EYAKnGa90XJTgg/view', '2026-10-14T09:40:00', 128),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv8cmefb0kb', '2026-10-14', 'Chi', 5000, 'Tiền mặt', '', 'Đi lại', 'Gửi xe', 'GENACIFIC', '2026-10-14T23:53:00', 129),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv8cn0im0d6', '2026-10-14', 'Chi', 30000, 'Vietcombank', '', 'Ăn uống', 'Ăn tối', 'Cơm Tấm', '2026-10-14T23:53:00', 130),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv8coc91072', '2026-10-14', 'Thu', 162769, 'Vietcombank', '', 'Lương', 'Grab', 'Lương Grab', '2026-10-14T23:54:00', 131),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv8cpdon0lb', '2026-10-14', 'Chi', 10000, 'Tiền mặt', '', 'Ăn uống', 'Drink', 'Nước Mía', '2026-10-14T23:55:00', 132),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv8cpmkl0x3', '2026-10-14', 'Thu', 2000, 'Tiền mặt', '', 'Lương', 'Tip Grab', 'Tip Grab', '2026-10-14T23:55:00', 133),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv9a0ifi0ze', '2026-10-14', 'Chuyển khoản', 30000, 'Vietcombank', 'MoMo', '', '', 'Điều Chỉnh Số Dư', '2026-10-14T23:56:00', 134),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv99vw6g0ur', '2026-10-15', 'Thu', 300000, 'Vietcombank', '', 'Lương', 'Gia Đình', 'Ba', '2026-10-15T08:30:00', 135),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv99wuh90lo', '2026-10-15', 'Chi', 25000, 'Vietcombank', '', 'Ăn uống', 'Ăn sáng', 'Bánh Cuốn', '2026-10-15T09:00:00', 136),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv9a777i0th', '2026-10-15', 'Chi', 87800, 'Vietcombank', '', 'Mua sắm', 'Shopee', 'SETUP BÀN THỜ', '2026-10-15T10:15:00', 137),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv99xwbg03m', '2026-10-15', 'Thu', 83, 'MoMo', '', 'Đầu tư & lãi', 'Tiền Lãi', 'Tiền Lời TTT', '2026-10-15T15:25:00', 138),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvaa7dem0c2', '2026-10-15', 'Chi', 10000, 'Vietcombank', '', 'Ăn uống', 'Drink', 'Bánh Bao Chiên  | MindX
https://drive.google.com/file/d/1_ZUBp60B_SHt5rGBQFEE4urgDbCJByRj/view', '2026-10-15T16:45:00', 139),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvb32r3m0r4', '2026-10-15', 'Thu', 200000, 'Vietcombank', '', 'Lương', 'Lương Mindx', 'KPI MindX', '2026-10-15T17:00:00', 140),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv9ag49s0z3', '2026-10-15', 'Chi', 5000, 'Tiền mặt', '', 'Đi lại', 'Gửi xe', 'GENACIFIC', '2026-10-15T18:00:00', 141),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv9afniu0v6', '2026-10-15', 'Thu', 29550, 'Grab', '', 'Lương', 'Grab', 'GRAB Thưởng Ngọc 14/10/2026', '2026-10-15T18:00:00', 142),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmv9phrvr07g', '2026-10-15', 'Chi', 34000, 'Vietcombank', '', 'Ăn uống', 'Ăn tối', 'Cơm Gà', '2026-10-15T22:41:00', 143),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvayi03k0fn', '2026-10-16', 'Thu', 87, 'MoMo', '', 'Đầu tư & lãi', 'Tiền Lãi', 'Tiền Lời TTT Ngày 151026', '2026-10-16T04:26:00', 144),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvaa8iks0j8', '2026-10-16', 'Chi', 40000, 'Tiền mặt', '', 'Ăn uống', 'Ăn trưa', 'Bún Bò', '2026-10-16T08:21:00', 145),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvamj5880ep', '2026-10-16', 'Chi', 5000, 'Tiền mặt', '', 'Đi lại', 'Gửi xe', 'GENACIFIC', '2026-10-16T17:00:00', 146),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvayp94j0vs', '2026-10-16', 'Chuyển khoản', 93479, 'Grab', 'Vietcombank', '', '', 'Điều Chỉnh Số Dư', '2026-10-16T19:46:00', 147),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvayqewq09i', '2026-10-16', 'Chuyển khoản', 1019, 'MoMo', 'Vietcombank', '', '', 'Điều Chỉnh Số Dư', '2026-10-16T19:47:00', 148),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvayryon0et', '2026-10-16', 'Chuyển khoản', 19000, 'Vietcombank', 'Tiền mặt', '', '', 'Điều Chỉnh Số Dư', '2026-10-16T19:48:00', 149),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvb35jzg03q', '2026-10-16', 'Chi', 25000, 'Tiền mặt', '', 'Ăn uống', 'Ăn tối', 'Hủ Tiếu', '2026-10-16T21:51:00', 150),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvc2g2yc0y0', '2026-10-17', 'Thu', 87, 'MoMo', '', 'Đầu tư & lãi', 'Tiền Lãi', 'Tiền Lời TTT Ngày 16/10/26', '2026-10-17T04:25:00', 151),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvc2mzjy0qy', '2026-10-17', 'Chi', 100000, 'Tiền mặt', '', 'Đi lại', 'Xăng xe', 'Xăng', '2026-10-17T09:30:00', 152),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvc2gfla02n', '2026-10-17', 'Chi', 30000, 'Tiền mặt', '', 'Ăn uống', 'Ăn trưa', 'Bún Riêu ', '2026-10-17T12:00:00', 153),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvc2h7ue08k', '2026-10-17', 'Chi', 25000, 'Tiền mặt', '', 'Ăn uống', 'Drink', 'Ngô Gia', '2026-10-17T14:00:00', 154),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvc2660v07', '2026-10-17', 'Chi', 20000, 'Tiền mặt', '', 'Ăn uống', 'Drink', 'Bánh Chiên ', '2026-10-17T14:11:00', 155),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvcl0pa106s', '2026-10-17', 'Chi', 20000, 'Tiền mặt', '', 'Ăn uống', 'Ăn tối', 'Bánh Mì Nướng', '2026-10-17T22:59:00', 156),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvdedpfc07n', '2026-10-18', 'Chi', 25000, 'Tiền mặt', '', 'Ăn uống', 'Ăn sáng', 'Bún Riêu', '2026-10-18T12:41:00', 157),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvdee4g90pd', '2026-10-18', 'Chi', 20000, 'Tiền mặt', '', 'Mua sắm', 'Tạp Hóa', 'Tạp Hóa', '2026-10-18T12:41:00', 158),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvdfberi0gb', '2026-10-18', 'Thu', 87, 'MoMo', '', 'Đầu tư & lãi', 'Tiền Lãi', 'Tiền Lời TTT Ngày 17/10/26', '2026-10-18T13:07:00', 159),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvdhdzzk06j', '2026-10-18', 'Chi', 5000, 'Vietcombank', '', 'Liên lạc', 'iCloud', 'iCloud ++', '2026-10-18T14:05:00', 160),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvdhxx8j06r', '2026-10-18', 'Thu', 3000, 'MoMo', '', 'Đầu tư & lãi', 'Tiền Lãi', 'voucher hoàn tiền momo -> TTT', '2026-10-18T14:20:00', 161),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvdi18pk0nc', '2026-10-18', 'Chuyển khoản', 20000, 'Tiền mặt', 'Vietcombank', '', '', '', '2026-10-18T14:23:00', 162),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvdi1k600r4', '2026-10-18', 'Điều chỉnh', -34485, 'Vietcombank', '', '', '', 'Cân đối không xác định', '2026-10-18T14:23:54', 163),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvg5v4bk07s', '2026-10-18', 'Thu', 12963, 'MoMo', '', 'Đầu tư & lãi', 'Tiền Lãi', 'Nạp tiền TTT', '2026-10-18T15:03:00', 164),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvdp895b0w9', '2026-10-18', 'Thu', 300000, 'MoMo', '', 'Lương', 'Gia Đình', 'Ba', '2026-10-18T17:44:00', 165),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmveqd5gn0m1', '2026-10-18', 'Chi', 95100, 'Vietcombank', '', 'Mua sắm', 'Đi chợ/siêu thị', 'Hoa 20/10 MindX
https://drive.google.com/file/d/1lOmkMZy4GZBcTLR27tUDS2SBrfFSveF_/view', '2026-10-18T20:30:00', 166),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmveqj6zr02f', '2026-10-19', 'Thu', 87, 'MoMo', '', 'Đầu tư & lãi', 'Tiền Lãi', 'Tiền Lời TTT Ngày 18/10/26', '2026-10-19T04:18:00', 167),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmveqfqe0083', '2026-10-19', 'Chi', 33000, 'Vietcombank', '', 'Ăn uống', 'Ăn trưa', 'Bún Măng Vịt SPF', '2026-10-19T11:06:00', 168),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvf7r8yw06', '2026-10-19', 'Chi', 33000, 'Vietcombank', '', 'Ăn uống', 'Drink', 'PHÚC LONG BE 1T1', '2026-10-19T14:00:00', 169),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvf7scr40du', '2026-10-19', 'Chi', 5000, 'Tiền mặt', '', 'Đi lại', 'Gửi xe', 'GENACIFIC', '2026-10-19T19:12:00', 170),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvfcga4z0rz', '2026-10-19', 'Chi', 20000, 'Tiền mặt', '', 'Ăn uống', 'Ăn tối', 'Bánh Mì Nướng', '2026-10-19T21:22:00', 171),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvfejxt90b', '2026-10-19', 'Chi', 20000, 'Tiền mặt', '', 'Ăn uống', 'Ăn tối', 'Bánh Mì Nướng', '2026-10-19T22:21:00', 172),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvfekyup0w', '2026-10-19', 'Chi', 23000, 'Tiền mặt', '', 'Mua sắm', 'Tạp Hóa', 'TẠP HÓA CLEAR GỘI ĐẦU + BÁNH MÌ NGỌT', '2026-10-19T22:22:00', 173),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvfzpslt0z3', '2026-10-20', 'Thu', 121, 'MoMo', '', 'Đầu tư & lãi', 'Tiền Lãi', 'Tiền Lời TTT Ngày 19/10/26', '2026-10-20T03:55:00', 174),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvfzrgk80kx', '2026-10-20', 'Chi', 1100000, 'MoMo', '', 'Trả nợ', 'Trả nợ', 'SHOPEE
https://drive.google.com/file/d/1eXG6Nabg5iO66yvOU747RJJRFhvCCdJk/view
https://drive.google.com/file/d/1J8tQHekDu8E7wfwPS19p41IYr1HZttot/view', '2026-10-20T08:15:00', 175),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvg5wsf50ob', '2026-10-20', 'Chi', 70000, 'Vietcombank', '', 'Hiếu hỉ', 'Hiếu Hỉ', 'HOA 20/10 TK MINDX
https://drive.google.com/file/d/1-3C2vFWraDJe3KXAdXvixN3_2C1ZnxQq/view', '2026-10-20T10:39:00', 176),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvg5tc7f0ij', '2026-10-20', 'Chi', 38000, 'Vietcombank', '', 'Ăn uống', 'Ăn trưa', 'Bún Măng Vịt SPF', '2026-10-20T11:04:00', 177),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvgk421y0vx', '2026-10-20', 'Chi', 78000, 'Vietcombank', '', 'Hiếu hỉ', 'Sinh Nhật', 'SINH NHẬT - C DUNG - MINDX
https://drive.google.com/file/d/1nzHdSCXpNKXrwkvbDsqp1tDqP_soNzD-/view', '2026-10-20T11:53:00', 178),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvgjqv0807p', '2026-10-20', 'Chi', 5000, 'Tiền mặt', '', 'Đi lại', 'Gửi xe', 'GENACIFIC', '2026-10-20T17:34:00', 179),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvi7lm5m0m4', '2026-10-20', 'Chuyển khoản', 200000, 'Vietcombank', 'Grab', '', '', 'https://drive.google.com/file/d/1ZjfLbZVC7IH2owN5Mg4Ycd4fiepGNPaN/view', '2026-10-20T17:40:00', 180),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvgktc600mk', '2026-10-20', 'Chi', 98000, 'Vietcombank', '', 'Liên lạc', 'Card ĐT', 'VIETTEL TAMMI
https://drive.google.com/file/d/1pwRj6a8vhVVitoxK47bOxFpE1GodOKL_/view
https://drive.google.com/file/d/1t8CccYbSvwQSgWFPoOLrdHDGzW34xyw7/view', '2026-10-20T18:02:00', 181),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvi6z2jq0uz', '2026-10-20', 'Chi', 21010, 'Vietcombank', '', 'Mua sắm', 'Đi chợ/siêu thị', 'BHX', '2026-10-20T18:45:00', 182),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvi6ffnd06v', '2026-10-21', 'Chi', 100000, 'Vietcombank', '', 'Ăn uống', 'Ăn trưa', 'Lẩu MINDX To Ký
https://drive.google.com/file/d/1I-lsEbqLTejyLKvCspdze_bogp187o99/view
https://drive.google.com/file/d/1J1Ke5PFn5283qlsBMbPLPsBTr9__aDGy/view', '2026-10-21T12:00:00', 183),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvi6iukx0u0', '2026-10-21', 'Chi', 5000, 'Tiền mặt', '', 'Đi lại', 'Gửi xe', 'GENACIFIC', '2026-10-21T18:00:00', 184),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvi71hbo04d', '2026-10-21', 'Thu', 300000, 'Vietcombank', '', 'Lương', 'Gia Đình', 'Ba', '2026-10-21T18:45:00', 185),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvi6j6xx03v', '2026-10-21', 'Chi', 35000, 'Vietcombank', '', 'Sức khỏe', 'Pharmacity', 'Khẩu Trang Y Tế
https://drive.google.com/file/d/1zjmbEUNzIkoUQ-PnrOUNX3CAXVVT5KUA/view', '2026-10-21T20:50:00', 186),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvi6hygl09k', '2026-10-21', 'Chi', 8000, 'Vietcombank', '', 'Ăn uống', 'Ăn khuya', 'Bánh Mì Ngọt
https://drive.google.com/file/d/1aCX8pcpM5_gMJiZ2Ijw4LKi7TU0pPlmw/view', '2026-10-21T20:59:00', 187),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvi6ka560uv', '2026-10-21', 'Chi', 20000, 'Vietcombank', '', 'Ăn uống', 'Ăn tối', 'Bánh Mì Nướng
https://drive.google.com/file/d/17MAQRRT4PNjMTa0FPxcFCr0iZVvxEI1R/view', '2026-10-21T21:00:00', 188),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvi78lwl0sv', '2026-10-21', 'Chuyển khoản', 16746, 'MoMo', 'Vietcombank', '', '', '', '2026-10-21T21:20:00', 189),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvi8p8bl01t', '2026-10-21', 'Chuyển khoản', 30000, 'Tiền mặt', 'Vietcombank', '', '', 'Cân Đối', '2026-10-21T22:01:00', 190),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvi8q7te071', '2026-10-21', 'Điều chỉnh', -42963, 'Vietcombank', '', '', '', 'Chênh lệch không xác định (cân đối)', '2026-10-21T22:01:56', 191),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmviwh6o801p', '2026-10-22', 'Chi', 15000, 'Vietcombank', '', 'Ăn uống', 'Drink', 'Mè Đen
https://drive.google.com/file/d/1mYwTOVkeH3v5yEh2RNvsc-0yspN_-tCV/view', '2026-10-22T08:25:00', 192),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmviwfzm0098', '2026-10-22', 'Chi', 20000, 'Vietcombank', '', 'Ăn uống', 'Ăn sáng', 'Xôi Mặn
https://drive.google.com/file/d/1RNmUWrM31qHve01TLJl-nVy5seglyFCg/view', '2026-10-22T08:56:00', 193),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvjldyw10qh', '2026-10-22', 'Chi', 30000, 'Vietcombank', '', 'Ăn uống', 'Ăn tối', 'Cơm Tấm', '2026-10-22T17:20:00', 194),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvjlh7em0fg', '2026-10-22', 'Chi', 13000, 'Vietcombank', '', 'Ăn uống', 'Ăn trưa', 'Sinh Nhật C Dung || MindX
https://drive.google.com/file/d/1R7wi47eTrYoryqhxDcsnf7cQ4_okZF2s/view', '2026-10-22T17:48:00', 195),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvjlfzoc0wa', '2026-10-22', 'Chi', 15000, 'Vietcombank', '', 'Ăn uống', 'Ăn tối', 'SỮA ĐẬU ĐỎ
https://drive.google.com/file/d/1zXpllUDbbU0Ydbgb7U5abBF0JogBy0av/view', '2026-10-22T20:29:00', 196),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvl9bna7028', '2026-10-23', 'Thu', 121, 'MoMo', '', 'Đầu tư & lãi', 'Tiền Lãi', 'Tiền Lời TTT Ngày 22/10/2026', '2026-10-23T06:52:00', 197),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvkpcuq20ld', '2026-10-23', 'Chi', 38000, 'Vietcombank', '', 'Ăn uống', 'Ăn trưa', 'Bún Măng Vịt SPF
https://drive.google.com/file/d/1kZgAA3Jw6Fd7IKqgJjsn-yEfyRRfPJjc/view', '2026-10-23T12:00:00', 198),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvl6ook40ae', '2026-10-23', 'Chi', 5000, 'Vietcombank', '', 'Đi lại', 'Gửi xe', 'GENACIFIC', '2026-10-23T13:30:00', 199),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvl6reim0j', '2026-10-23', 'Thu', 500000, 'Vietcombank', '', 'Lương', 'Gia Đình', 'Ba', '2026-10-23T17:22:00', 200),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvl6tsw80ka', '2026-10-23', 'Chi', 39500, 'Vietcombank', '', 'Liên lạc', 'CCIC', 'SIM WINTEL MOMO
https://drive.google.com/file/d/1nTcc8sdv6FZuuVooTX0GOqLAicgif7mC/view', '2026-10-23T19:42:00', 201),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvl6pw280q', '2026-10-23', 'Chi', 30040, 'Vietcombank', '', 'Mua sắm', 'Đi chợ/siêu thị', 'BHX
https://drive.google.com/file/d/1XCMYwdEqotzVQzCv4JIiGSLGzP2kv-Dw/view', '2026-10-23T20:20:00', 202),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvl6pcv30xt', '2026-10-23', 'Chi', 30000, 'Tiền mặt', '', 'Ăn uống', 'Ăn tối', 'Hủ Tiếu', '2026-10-23T23:28:00', 203),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvmdx99e0u5', '2026-10-24', 'Chi', 40000, 'Vietcombank', '', 'Ăn uống', 'Ăn trưa', 'Bún Măng Vịt SPF', '2026-10-24T12:00:00', 204),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvmdy85u0lb', '2026-10-24', 'Chi', 50000, 'Vietcombank', '', 'Đi lại', 'Gửi xe', 'THẺ XE GEN', '2026-10-24T13:30:00', 205),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvmdyqas0mn', '2026-10-24', 'Chi', 30000, 'Tiền mặt', '', 'Ăn uống', 'Ăn tối', 'Hủ Tiếu', '2026-10-24T19:39:00', 206),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvmm1qya03b', '2026-10-24', 'Chi', 20000, 'Tiền mặt', '', 'Mua sắm', 'Tạp Hóa', 'Bột Giặt ABA', '2026-10-24T23:25:00', 207),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvmm3gdi0k5', '2026-10-24', 'Chi', 35000, 'Vietcombank', '', 'Ăn uống', 'Ăn vặt', 'SPF TOCO', '2026-10-24T23:27:00', 208),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvnxdld30in', '2026-10-25', 'Chi', 40000, 'Vietcombank', '', 'Ăn uống', 'Ăn trưa', 'SPF BUN MANG VIT GD THE TREN INTERNET SO THE 489044...4248
https://drive.google.com/file/d/1cpzz83-BJTkSZzIrCI9I1YlejK5e6sS5/view', '2026-10-25T11:32:00', 209),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvnxhgf30aq', '2026-10-25', 'Chi', 10000, 'Vietcombank', '', 'Ăn uống', 'Drink', 'Nước Mía
https://drive.google.com/file/d/1NHAiFOKv0XENUE7dlRzxY-_cWX0lg5nV/view', '2026-10-25T13:52:00', 210),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvnxcd2v0r5', '2026-10-25', 'Chi', 93199, 'Vietcombank', '', 'Đi lại', 'Xăng xe', 'Xăng - VISA ECO
https://drive.google.com/file/d/1OYHhiMLgIc82TcBktve1yWO0VNNZyb1i/view', '2026-10-25T15:00:00', 211),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvp0bbog0rp', '2026-10-25', 'Chi', 30000, 'Tiền mặt', '', 'Mua sắm', 'Shop', 'Quạt tay - Chùa Đức Hòa', '2026-10-25T15:40:00', 212),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvp0c3s60qw', '2026-10-25', 'Chi', 20000, 'Tiền mặt', '', 'Hiếu hỉ', 'PS', 'Cho bà - Cổng - Chùa Đức Hòa', '2026-10-25T15:41:00', 213),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvnxfhtt017', '2026-10-25', 'Chi', 31000, 'Vietcombank', '', 'Ăn uống', 'Drink', 'Ngô Gia - Trà Xanh Sữa
https://drive.google.com/file/d/1HbXumkfdxv57nibReTiyDoMqpTFu9oMI/view
https://drive.google.com/file/d/1Eq0HxUMXTm4fjv6rWEAec2Fop-eGEA0C/view', '2026-10-25T21:32:00', 214),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvp0hc0h0gz', '2026-10-26', 'Thu', 9, 'Vietcombank', '', 'Đầu tư & lãi', 'Tiền Lãi', 'TTT
https://drive.google.com/file/d/10vqEdIiN5n-kwlkeBfxPMbKBa4gDphK9/view', '2026-10-26T06:24:00', 215),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvp0dqso0id', '2026-10-26', 'Chi', 20000, 'Vietcombank', '', 'Ăn uống', 'Ăn sáng', 'Xôi Mặn
https://drive.google.com/file/d/18OUhqdsAhFPFLfmyIZ80NW2Vc9Z_QuRE/view', '2026-10-26T08:32:00', 216),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvp0aolu0kw', '2026-10-26', 'Chi', 30000, 'Vietcombank', '', 'Ăn uống', 'Drink', 'BeFood - Phúc Long 1t1
https://drive.google.com/file/d/1H7f0Swyqg8cnm24CZawEtnFS5AQv0yua/view', '2026-10-26T15:40:00', 217),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvp0ml9k08u', '2026-10-26', 'Chuyển khoản', 329000, 'Vietcombank', 'Tiền mặt', '', '', 'Điều Chỉnh Số Dư', '2026-10-26T15:49:00', 218),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvp0g62f0ns', '2026-10-26', 'Chi', 30000, 'Vietcombank', '', 'Mua sắm', 'Shopee', 'Shopee Vớ Trắng x 10
https://drive.google.com/file/d/1Oc0lWPeIuDPNnjFVzf-7qzBXOkowzbHQ/view', '2026-10-26T16:05:00', 219),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvpfw2qd0kw', '2026-10-26', 'Thu', 131777, 'Vietcombank', '', 'Lương', 'Grab', 'Lương Grab', '2026-10-26T22:56:00', 220),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvpfwp9z0d4', '2026-10-26', 'Thu', 35000, 'Tiền mặt', '', 'Lương', 'Tip Grab', 'Tip Grab', '2026-10-26T22:57:00', 221),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvpfxx9p0qr', '2026-10-26', 'Chi', 25000, 'Tiền mặt', '', 'Ăn uống', 'Ăn khuya', 'Bánh Bông Lan', '2026-10-26T22:58:00', 222),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvpfyd7a0hx', '2026-10-26', 'Chi', 15000, 'Tiền mặt', '', 'Ăn uống', 'Drink', 'Nước Cam 15k', '2026-10-26T22:58:00', 223),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvq2hrzb0o1', '2026-10-27', 'Chi', 3000, 'Tiền mặt', '', 'Đi lại', 'Sữa Xe', 'Bơm Bánh Xe', '2026-10-27T07:30:00', 224),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvq2heo40oy', '2026-10-27', 'Chi', 30000, 'Vietcombank', '', 'Ăn uống', 'Drink', 'BeFood - Phúc Long 1t1
https://drive.google.com/file/d/1H7f0Swyqg8cnm24CZawEtnFS5AQv0yua/view', '2026-10-27T09:29:00', 225),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvq2w7vg0v4', '2026-10-27', 'Chuyển khoản', 235000, 'Vietcombank', 'Tiền mặt', '', '', '', '2026-10-27T09:40:00', 226),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvq2whtg0vv', '2026-10-27', 'Chuyển khoản', 113000, 'Grab', 'Tiền mặt', '', '', '', '2026-10-27T09:40:00', 227),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvq2wx570tp', '2026-10-27', 'Điều chỉnh', -39061, 'Grab', '', '', '', 'Chênh lệch không xác định (cân đối)', '2026-10-27T09:41:20', 228),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvqwce670yo', '2026-10-27', 'Chi', 40000, 'Vietcombank', '', 'Ăn uống', 'Ăn trưa', 'Bún Măng Vịt SPF', '2026-10-27T12:00:00', 229),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvqwd44v0wz', '2026-10-27', 'Chi', 36000, 'Vietcombank', '', 'Ăn uống', 'Drink', 'Grab - Trà -Tô Ký', '2026-10-27T15:00:00', 230),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvqwduy804k', '2026-10-27', 'Chi', 38000, 'Tiền mặt', '', 'Ăn uống', 'Ăn tối', 'Hủ Tiếu Mọc - Bà Tám - QUANG TRUNG', '2026-10-27T21:30:00', 231),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvrjza3b09s', '2026-10-28', 'Chi', 39000, 'Vietcombank', '', 'Ăn uống', 'Ăn trưa', 'SPF BÚN BÒ XÍ QUÁCH 581 QUANG TRUNG
https://drive.google.com/file/d/1nruihgBPVPfj0LJ9ORd1SnCoyJDDvpQq/view
https://drive.google.com/file/d/1NT1wC6eVg73tplL5vTOEH0S6uio3Q0Jx/view', '2026-10-28T10:26:00', 232),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvtke9pi0k8', '2026-10-28', 'Thu', 300000, 'Vietcombank', '', 'Lương', 'Gia Đình', 'Ba', '2026-10-28T17:00:00', 233),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvtkc4kg0s8', '2026-10-28', 'Chi', 135000, 'Vietcombank', '', 'Ăn uống', 'Ăn tối', 'SPICIBOX
https://drive.google.com/file/d/13gMTNlUcp7h5ePAlBkD8U1z77zSWxSMj/view', '2026-10-28T20:12:00', 234),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvtkf2dk0ua', '2026-10-29', 'Chi', 13000, 'Vietcombank', '', 'Ăn uống', 'Ăn sáng', 'BHX - RAU + STING
https://drive.google.com/file/d/1QkM7ldU3GCDKjWRRyCqOk0mj8zWrGgNi/view', '2026-10-29T08:37:00', 235),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvtkb0d00o6', '2026-10-29', 'Chi', 25000, 'Tiền mặt', '', 'Ăn uống', 'Ăn tối', 'Hủ Tiếu Hồ Bơi', '2026-10-29T20:11:00', 236),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvtkhe0t0w8', '2026-10-29', 'Chi', 90000, 'Tiền mặt', '', 'Đi lại', 'Xăng xe', 'Xăng', '2026-10-29T20:16:00', 237),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvtkgxly0qn', '2026-10-29', 'Chi', 2000, 'Tiền mặt', '', 'Mua sắm', 'Tạp Hóa', 'ĐÁ', '2026-10-29T20:16:00', 238),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvtkjyp90j7', '2026-10-29', 'Thu', 37840, 'Grab', '', 'Lương', 'Grab', 'Lương Grab', '2026-10-29T20:18:00', 239),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvuchau505k', '2026-10-30', 'Chi', 80000, 'Tiền mặt', '', 'Trả nợ', 'Trả nợ', 'Kim Như Ý', '2026-10-30T09:20:00', 240),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvufyao90es', '2026-10-30', 'Chi', 39000, 'Vietcombank', '', 'Ăn uống', 'Ăn trưa', 'SPF - BÚN BÒ NẠM CHẢ + RAU THÊM - VISA ECO
https://drive.google.com/file/d/1lGSC7rBnBUwCYd39PBCp3_JPZL_JfHt7/view
https://drive.google.com/file/d/10CTfH2sttNHV4Umn0oENkCItMvE7ngOU/view', '2026-10-30T10:57:00', 241),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvxbes030ci', '2026-10-30', 'Thu', 2000000, 'Vietcombank', '', 'Lương', 'Gia Đình', 'Anh Hai - MC
https://drive.google.com/file/d/1jkzAeuCnQ4V0eF5kEw0iVDL2GqLHEYAq/view', '2026-10-30T17:27:00', 242),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvw1v9uz0dx', '2026-10-31', 'Chi', 30000, 'Vietcombank', '', 'Ăn uống', 'Ăn trưa', 'SPF - Bún Măng Vịt
https://drive.google.com/file/d/1fCAhIv3rLgTngVEZKFHcgOb91xrFkBSE/view', '2026-10-31T12:00:00', 243),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvxafrsn09l', '2026-10-31', 'Chi', 44000, 'Vietcombank', '', 'Ăn uống', 'Ăn tối', 'Cá Viên - MindX
https://drive.google.com/file/d/1WV1hhOEIqSc6T1PKdGOGke8ZSvFp6IGS/view', '2026-10-31T20:00:00', 244),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvxb0b73010', '2026-10-31', 'Chi', 21200, 'Vietcombank', '', 'Ăn uống', 'Ăn vặt', 'Win+ Mirinda Vải
https://drive.google.com/file/d/1Zpyzs-Ix2Vr5H0mh6-nuCP38ks12C7W4/view', '2026-10-31T21:25:00', 245),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvxauist0xz', '2026-11-01', 'Thu', 30, 'Vietcombank', '', 'Đầu tư & lãi', 'Tiền Lãi', 'Lãi Tài Khoản Thanh Toán - TCB
https://drive.google.com/file/d/1sfSG3ekoWYOTcHOcQi8388LM2L5vx16L/view', '2026-11-01T00:23:00', 246),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvxato26011', '2026-11-01', 'Thu', 300000, 'MoMo', '', 'Lương', 'Gia Đình', 'Ba
https://drive.google.com/file/d/1tPYLuKZqe-L-cVm3dbWAPn5U0Tv04B_l/view', '2026-11-01T07:42:00', 247),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvxaw90h0xv', '2026-11-01', 'Chi', 20000, 'Vietcombank', '', 'Ăn uống', 'Ăn sáng', 'Tạp Hóa - Bánh Mì Tươi + Sting
https://drive.google.com/file/d/1j9iHvfTqKHxHlP_pM2414s9y71ymnmsV/view', '2026-11-01T10:59:00', 248),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvxbjxf30yk', '2026-11-01', 'Chuyển khoản', 25000, 'Tiền mặt', 'Grab', '', '', 'Điều Chỉnh Số Dư 01-11-2026', '2026-11-01T11:17:00', 249),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvxi8sq20qa', '2026-11-01', 'Chi', 32000, 'Tiền mặt', '', 'Ăn uống', 'Ăn trưa', 'Cơm Gà Thạch Lam Đường_Số_5', '2026-11-01T14:24:00', 250),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvxv73ry0um', '2026-11-01', 'Chi', 20000, 'Vietcombank', '', 'Mua sắm', 'Vé số', 'Viettlot
https://drive.google.com/file/d/1_oi5ysANMdCmWIAkNwkosiht5GZ3efBU/view', '2026-11-01T20:27:00', 251),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvxypuvu0cz', '2026-11-01', 'Chi', 35000, 'Tiền mặt', '', 'Ăn uống', 'Ăn tối', 'BHX - Rau + Sting
https://drive.google.com/file/d/1cy_DtuYrfcsgrtJCfbk_trlNimk3XJ0i/view', '2026-11-01T22:05:00', 252),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw00zdrx0i3', '2026-11-02', 'Chi', 50000, 'Tiền mặt', '', 'Đi lại', 'Xăng xe', 'Xăng ', '2026-11-02T22:00:00', 253),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvzhsr5e0fh', '2026-11-02', 'Chi', 40000, 'MoMo', '', 'Mua sắm', 'Tạp Hóa', 'Tạp Hóa - ABA + Clear
https://drive.google.com/file/d/1ZLH3X8vqRqZCNpF9yHtDVGmRTq3dq4oF/view', '2026-11-02T23:47:00', 254),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvzhuawl0r5', '2026-11-02', 'Chi', 25000, 'Vietcombank', '', 'Ăn uống', 'Ăn tối', 'Hủ Tiếu Cầu Bưng
https://drive.google.com/file/d/1jsYQX0aE5uc_spGQy0b5VmW2GW0kWz_2/view', '2026-11-02T23:49:00', 255),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvzhurr101r', '2026-11-02', 'Chi', 15000, 'Tiền mặt', '', 'Ăn uống', 'Drink', 'Nước Cam Hương Lộ 3', '2026-11-02T23:49:00', 256),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmvzhveeg0be', '2026-11-02', 'Thu', 20000, 'Tiền mặt', '', 'Lương', 'Tip Grab', 'Tip Grab 02/11/2026', '2026-11-02T23:49:00', 257),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw00iclm0rj', '2026-11-02', 'Thu', 203905, 'Grab', '', 'Lương', 'Grab', 'Grab 02/11/2026
https://drive.google.com/file/d/1wX6hLO73jWtDVlcyFFg-CLKXAyglQ3wZ/view', '2026-11-02T23:59:00', 258),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw00lc1k010', '2026-11-03', 'Chi', 40000, 'Vietcombank', '', 'Ăn uống', 'Ăn trưa', 'Bún Bò - MindX
https://drive.google.com/file/d/1Ju59NJmAvbJlgLKic08NBnxyXbmOAwMZ/view', '2026-11-03T08:34:00', 259),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw013vhf0is', '2026-11-03', 'Chuyển khoản', 1000000, 'Vietcombank', 'MoMo', '', '', 'CK - Túi Thần Tài
https://drive.google.com/file/d/1wQhreVmZqgkkowFP-29bBwDcK1fpmspD/view', '2026-11-03T08:48:00', 260),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw014cdb0cj', '2026-11-03', 'Chuyển khoản', 500000, 'Grab', 'MoMo', '', '', 'Điều Chỉnh Số Dư 03-11-2026
https://drive.google.com/file/d/11MF-QxJlr_pFDSBmg0hgUJ48T8zHZl2P/view', '2026-11-03T08:48:00', 261),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw014vlv0dk', '2026-11-03', 'Chuyển khoản', 65000, 'Vietcombank', 'Tiền mặt', '', '', 'Điều Chỉnh Số Dư 03-11-2026', '2026-11-03T08:49:00', 262),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw015kit0zz', '2026-11-03', 'Chuyển khoản', 96072, 'Grab', 'Vietcombank', '', '', 'Điều Chỉnh Số Dư 03-11-2026', '2026-11-03T08:49:00', 263),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw0172zc0mc', '2026-11-03', 'Điều chỉnh', -133999, 'Vietcombank', '', '', '', 'Chênh lệch không xác định (cân đối)', '2026-11-03T08:50:58', 264),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw0y8mii0mw', '2026-11-03', 'Thu', 1800000, 'MoMo', '', 'Lương', 'Gia Đình', 'Ba
https://drive.google.com/file/d/1Y0_0hCCWlDAiquyuzNGPIh64mqXLR_n7/view', '2026-11-03T18:05:00', 265),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw0we9zv0sb', '2026-11-03', 'Chi', 27000, 'Vietcombank', '', 'Ăn uống', 'Ăn tối', 'Bún Chay + Sữa Gạo Lứt
https://drive.google.com/file/d/1Zxw2FMLz9Z9M1l07GnHrzACENPOZLCZm/view
https://drive.google.com/file/d/1rxYTIf9GZSo3m0hb0cAUyogOn_0o8Wai/view', '2026-11-03T18:16:00', 266),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw0ygheg0s4', '2026-11-03', 'Chi', 60000, 'Vietcombank', '', 'Sức khỏe', 'Hair', 'Phan Tiến Baber
https://drive.google.com/file/d/1mK_CfqcEb-PKcrEQUr7n0J8ErU4HMbCI/view', '2026-11-03T18:42:00', 267),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw0wfv6i0at', '2026-11-03', 'Chuyển khoản', 900000, 'Vietcombank', 'Grab', '', '', 'TCB -> Nạp VTD Grab
https://drive.google.com/file/d/1py8LnTO_YQycLqQp7IVA0nvYo_Z2tiYU/view', '2026-11-03T23:25:00', 268),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw0whtah0qa', '2026-11-03', 'Chi', 15000, 'Tiền mặt', '', 'Ăn uống', 'Drink', 'Nước Cam 15k', '2026-11-03T23:27:00', 269),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw0x1tl0039', '2026-11-03', 'Thu', 170418, 'Grab', '', 'Lương', 'Grab', 'Grab 03/11/2026', '2026-11-03T23:42:00', 270),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw0x2j0n02s', '2026-11-03', 'Chi', 20000, 'Grab', '', 'Ăn uống', 'Ăn vặt', 'Bánh Mì Nướng
https://drive.google.com/file/d/1MMr8FhfB01fan-12eXNlNpMHFG2avXrj/view', '2026-11-03T23:43:00', 271),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw0x34uj0tw', '2026-11-03', 'Thu', 5000, 'Tiền mặt', '', 'Lương', 'Tip Grab', 'Tip Grab 03/11/2026', '2026-11-03T23:43:00', 272),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw0yedfr0bz', '2026-11-03', 'Chuyển khoản', 784424, 'Grab', 'Vietcombank', '', '', '', '2026-11-03T23:50:00', 273),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw0yervl0it', '2026-11-03', 'Chuyển khoản', 270000, 'Grab', 'Tiền mặt', '', '', '', '2026-11-03T23:50:00', 274),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw0yhjn10hu', '2026-11-03', 'Điều chỉnh', 1920, 'Vietcombank', '', '', '', 'Chênh lệch không xác định (cân đối)', '2026-11-03T23:50:00', 275),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw1iwvq20rl', '2026-11-04', 'Thu', 192, 'MoMo', '', 'Đầu tư & lãi', 'Tiền Lãi', 'Tiền lời Túi Thần Tài 03/11/2026
https://drive.google.com/file/d/1mPgd8LNPC8Y3eSXV7fe3vmE1WEaA0ooZ/view', '2026-11-04T03:25:00', 276),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw1h30tx08t', '2026-11-04', 'Chi', 35000, 'Vietcombank', '', 'Ăn uống', 'Ăn trưa', 'Bún Bò Đường Số 5
https://drive.google.com/file/d/1fhcag8TenU0vgCX0MPp3axGdNQ_eD-ml/view', '2026-11-04T07:30:00', 277),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw1jc2za038', '2026-11-04', 'Chi', 12000, 'Vietcombank', '', 'Sức khỏe', 'Pharmacity', 'Panadol _ Long Châu
https://drive.google.com/file/d/1BPI1KkyhInOp2rs5MqG9Yn-yLw3jzY_5/view', '2026-11-04T10:06:00', 278),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw1ucyxt0p4', '2026-11-04', 'Chi', 29000, 'Vietcombank', '', 'Ăn uống', 'Drink', 'SPF - Trà Bi Đao Sương Sáo - Visa Eco
https://drive.google.com/file/d/1N0ax-xJB-WDEfqZItg_fX27MvmgCygXM/view
https://drive.google.com/file/d/10GagQMh0n6Bjg44QXxu_WJ25d92bc_iJ/view
https://drive.google.com/file/d/1_WH3akJiEu-YzW2q6cEDZsOGq8NHq2ie/view', '2026-11-04T15:11:00', 279),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw33iv020dv', '2026-11-04', 'Chi', 60000, 'Vietcombank', '', 'Ăn uống', 'Ăn tối', 'Grab_Mì Cay - MindX
https://drive.google.com/file/d/1ePMlMzc9_UFF8zzwr2G51SY19y6RzGLh/view', '2026-11-04T21:27:00', 280),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw33gif40ir', '2026-11-04', 'Chi', 20000, 'Vietcombank', '', 'Ăn uống', 'Ăn vặt', 'Bánh Tráng - MindX
https://drive.google.com/file/d/1UcExSgaTmr418Q6nWYPhFczlt7YWTt_O/view', '2026-11-04T23:14:00', 281),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw33hef00nk', '2026-11-05', 'Thu', 192, 'MoMo', '', 'Đầu tư & lãi', 'Tiền Lãi', 'Tiền Lời Túi Thần Tài 04/11/2026
https://drive.google.com/file/d/1ePMlMzc9_UFF8zzwr2G51SY19y6RzGLh/view', '2026-11-05T03:22:00', 282),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw33exbz0y8', '2026-11-05', 'Chi', 31000, 'Vietcombank', '', 'Ăn uống', 'Drink', 'Ngô Gia - Trà Xanh Sữa
https://drive.google.com/file/d/15IC0lQH2_Pj23AQTi8gy0AbAd1JNj6qV/view', '2026-11-05T10:56:00', 283),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw3swllm0p8', '2026-11-05', 'Chi', 20000, 'Tiền mặt', '', 'Mua sắm', 'Vé số', 'Vé Số - Petro - Lê Trọng Tấn', '2026-11-05T18:05:00', 284),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw3svytj0jz', '2026-11-05', 'Chi', 80000, 'Tiền mặt', '', 'Đi lại', 'Xăng xe', 'Xăng - Petro - Lê Trọng Tấn', '2026-11-05T18:09:00', 285),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw3onnoy08v', '2026-11-05', 'Chi', 25000, 'Vietcombank', '', 'Ăn uống', 'Ăn tối', 'Hủ Tiếu Cầu Bưng
https://drive.google.com/file/d/1WCzA1NV00FY_sI7tvx4_3eG1_elvQw02/view', '2026-11-05T20:44:00', 286),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw3omrmg0ec', '2026-11-05', 'Chi', 33000, 'Vietcombank', '', 'Ăn uống', 'Drink', 'Tam Hảo - Lục Trà Sữa Mật Ong - Hương Lộ 3
https://drive.google.com/file/d/1G70n_vh63J7VeAmOCp-rYIaGazssp29u/view', '2026-11-05T20:49:00', 287),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw3tpg240lq', '2026-11-06', 'Thu', 192, 'MoMo', '', 'Đầu tư & lãi', 'Tiền Lãi', 'Tiền Lời Túi Thần Tài 05/11/2026', '2026-11-06T00:32:00', 288),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw4r9zfp08r', '2026-11-06', 'Chi', 30000, 'Vietcombank', '', 'Ăn uống', 'Ăn trưa', 'Hoành Thánh - Xuân Thức
https://drive.google.com/file/d/1jCURlE0u8HL3BF81Vvbmg0HaOCBlFB96/view', '2026-11-06T07:31:00', 289),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw4rh3kk0k', '2026-11-06', 'Chi', 2133093, 'MoMo', '', 'Trả nợ', 'Trả nợ', 'F88
https://drive.google.com/file/d/1FBthfGqf3oKtS3qS5RU16JZevoq9LufH/view', '2026-11-06T08:16:00', 290),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw6142cx046', '2026-11-06', 'Thu', 30000, 'Vietcombank', '', 'Thu khác', 'Thu khác', 'C Dung - Bún Măng Vịt 30/10', '2026-11-06T13:35:00', 291),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw60vf3m0yp', '2026-11-06', 'Thu', 2644, 'Vietcombank', '', 'Đầu tư & lãi', 'Tiền Lãi', 'Tiền Chênh Lệch Đơn Grab - NgôGia - MindX', '2026-11-06T13:48:00', 292),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw60osim0lg', '2026-11-06', 'Chuyển khoản', 230000, 'MoMo', 'Vietcombank', '', '', 'MoMo- TCB -Grab
https://drive.google.com/file/d/1EnpyFZeEFIofDI3odEdPZASUiyyfI2Pk/view', '2026-11-06T14:43:00', 293),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw60s1880o4', '2026-11-06', 'Chi', 9600, 'Vietcombank', '', 'Ăn uống', 'Drink', 'Ngô Gia - Thạch Đào + Tip Grab
https://drive.google.com/file/d/1Tt764nNabQ3wliy428AM6jWKwcE_Qfb6/view
https://drive.google.com/file/d/1OdaE8pzBu5jrsE81YkvNTcMtVqrgahXu/view', '2026-11-06T14:43:00', 294),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw4rxyf00e', '2026-11-06', 'Chi', 29711, 'Vietcombank', '', 'Ăn uống', 'Drink', 'Ngô Gia - Grab - Mindx Tô Ký
https://drive.google.com/file/d/1Tt764nNabQ3wliy428AM6jWKwcE_Qfb6/view
https://drive.google.com/file/d/1OdaE8pzBu5jrsE81YkvNTcMtVqrgahXu/view', '2026-11-06T16:30:00', 295),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw50l8wq09l', '2026-11-06', 'Chi', 45000, 'Vietcombank', '', 'Ăn uống', 'Ăn tối', 'Bánh Xèo Miền Trung
https://drive.google.com/file/d/1Wz7q2biblULbQ90csME5_aZ10cnx79dw/view', '2026-11-06T20:32:00', 296),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw60y3l102o', '2026-11-07', 'Chi', 7698, 'Vietcombank', '', 'Mua sắm', 'Tiktok', 'TopGIa - Giấy - -70k Quỹ Cơ Sở
https://drive.google.com/file/d/1PSVqUvethS_RJqbfFQrp2TgmptvxjPnM/view
https://drive.google.com/file/d/1OctR_aM_oSLZAmIuES05uYElZE-va_5-/view', '2026-11-07T10:12:00', 297),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw6ee35a06q', '2026-11-07', 'Chi', 25200, 'Vietcombank', '', 'Ăn uống', 'Ăn trưa', 'SPF - Voucher Bún Kiều Bảo
https://drive.google.com/file/d/1hNMvpdyxq79Oz29p01VFAm-3UjfbL9vp/view', '2026-11-07T17:49:00', 298),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw6ec4pw0mb', '2026-11-07', 'Chi', 56500, 'Vietcombank', '', 'Ăn uống', 'Ăn vặt', 'BHX - Bánh Pie + Lavie
https://drive.google.com/file/d/1wwaR3NfrUHFLu2aLirdCiDHT_fBH4aIT/view', '2026-11-07T19:45:00', 299),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw6eboib050', '2026-11-07', 'Chi', 30000, 'Vietcombank', '', 'Ăn uống', 'Ăn tối', 'Hủ Tiếu ĐS5
https://drive.google.com/file/d/1Qcv_qdq2WYaE5p8S0c_-KCyt9pHa3mba/view', '2026-11-07T19:45:00', 300),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw6ef7lc0h8', '2026-11-07', 'Chi', 12000, 'Tiền mặt', '', 'Ăn uống', 'Ăn vặt', 'Tạp Hóa - Đá + Snack', '2026-11-07T19:47:00', 301),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw6es6jx0yb', '2026-11-07', 'Chuyển khoản', 96000, 'Tiền mặt', 'MoMo', '', '', '', '2026-11-07T19:57:00', 302),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw6esykw0p', '2026-11-07', 'Chuyển khoản', 183193, 'Vietcombank', 'MoMo', '', '', '', '2026-11-07T19:58:00', 303),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw6esrk20nx', '2026-11-07', 'Chuyển khoản', 162, 'Grab', 'MoMo', '', '', '', '2026-11-07T19:58:00', 304),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw6et7yy0z7', '2026-11-07', 'Điều chỉnh', -15672, 'Vietcombank', '', '', '', 'Chênh lệch không xác định (cân đối)', '2026-11-07T19:58:48', 305),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw75k3f80qb', '2026-11-08', 'Thu', 332, 'MoMo', '', 'Đầu tư & lãi', 'Tiền Lãi', 'Tiền Lời Túi Thần Tài 07/11/2026
https://drive.google.com/file/d/14oJy11z6CDOR46byPrlUTYWvqWuCDyn0/view', '2026-11-08T02:39:00', 306),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwacxslq07', '2026-11-08', 'Chi', 34926, 'Vietcombank', '', 'Ăn uống', 'Drink', 'Ngô Gia - Cần Đước', '2026-11-08T14:17:00', 307),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw8n6voz0pr', '2026-11-08', 'Chi', 10000, 'Vietcombank', '', 'Ăn uống', 'Ăn vặt', 'Thạch Thảo Nguyên', '2026-11-08T20:30:00', 308),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw8njo3t0n4', '2026-11-09', 'Thu', 389, 'MoMo', '', 'Đầu tư & lãi', 'Tiền Lãi', 'Tiền Lời Túi Thần Tài 08/11/2026
https://drive.google.com/file/d/1YiBndKFAi3M2xE2wi6nDXPkssIYh_KfX/view', '2026-11-09T02:45:00', 309),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw8n89w807z', '2026-11-09', 'Thu', 500000, 'Tiền mặt', '', 'Lương', 'Gia Đình', 'Ba', '2026-11-09T09:29:00', 310),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw8n7pds0k9', '2026-11-09', 'Thu', 300000, 'Tiền mặt', '', 'Lương', 'Gia Đình', 'Mẹ', '2026-11-09T09:29:00', 311),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw8nqg4k01b', '2026-11-09', 'Chuyển khoản', 396000, 'Vietcombank', 'Tiền mặt', '', '', '', '2026-11-09T09:43:00', 312),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw8nr7op046', '2026-11-09', 'Chuyển khoản', 4189000, 'Vietcombank', 'MoMo', '', '', '', '2026-11-09T09:44:00', 313),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwacwymo0gr', '2026-11-09', 'Chi', 170000, 'Vietcombank', '', 'Mua sắm', 'Shopee', 'Áo Polo Đen - Mindx', '2026-11-09T14:16:00', 314),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw9h68st07e', '2026-11-09', 'Chi', 32000, 'Tiền mặt', '', 'Ăn uống', 'Ăn tối', 'Cơm Gà Thạch Lam Đường_Số_5', '2026-11-09T19:00:00', 315),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmw9h5f970g1', '2026-11-09', 'Chi', 15000, 'Tiền mặt', '', 'Ăn uống', 'Drink', 'Nước Cam Hương Lộ 3', '2026-11-09T23:27:00', 316),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwa7p2oh0ku', '2026-11-10', 'Thu', 456, 'MoMo', '', 'Đầu tư & lãi', 'Tiền Lãi', 'Tiền Lời Túi Thần Tài 09/11/2026
https://drive.google.com/file/d/1i_Y4yat8NspbGFDOFF5ZSn2lfwHeQi9R/view', '2026-11-10T02:36:00', 317),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwbgy6nx0to', '2026-11-10', 'Chi', 15000, 'Tiền mặt', '', 'Ăn uống', 'Drink', 'Nước Cam Hương Lộ 3', '2026-11-10T11:00:00', 318),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwa7n2640vq', '2026-11-10', 'Thu', 3587500, 'Vietcombank', '', 'Lương', 'Lương Mindx', 'MindX - MindX thanh toan luong thu lao thang 10.2026
https://drive.google.com/file/d/1rlB0BNOzCeaosV7TlyffHnFemimi6xF6/view', '2026-11-10T11:47:00', 319),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwac4y0l03o', '2026-11-10', 'Chi', 30000, 'Tiền mặt', '', 'Ăn uống', 'Ăn trưa', 'Hủ Tiếu XuanThuc', '2026-11-10T12:00:00', 320),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwacd1fd01l', '2026-11-10', 'Chi', 1563000, 'Vietcombank', '', 'Nhà cửa', 'Thuê nhà', 'https://drive.google.com/file/d/1F51CjkqucmqAEPi5e-B0e5NxnuLj3_Sd/view', '2026-11-10T14:01:00', 321),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwacno3i0t2', '2026-11-10', 'Chuyển khoản', 273000, 'Tiền mặt', 'Vietcombank', '', '', '', '2026-11-10T14:09:00', 322),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwacp5ty0oe', '2026-11-10', 'Chuyển khoản', 2502426, 'MoMo', 'Vietcombank', '', '', '', '2026-11-10T14:10:00', 323),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwbgz4hr0zz', '2026-11-10', 'Chi', 30000, 'Tiền mặt', '', 'Ăn uống', 'Ăn tối', 'Hủ Tiếu Cầu Bưng', '2026-11-10T22:00:00', 324),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwbh0klm0of', '2026-11-11', 'Thu', 342, 'MoMo', '', 'Đầu tư & lãi', 'Tiền Lãi', 'Tiền Lời Túi Thần Tài 10/11/2026', '2026-11-11T02:49:00', 325),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwes3egs062', '2026-11-11', 'Chi', 30000, 'Vietcombank', '', 'Ăn uống', 'Drink', 'Ngô Gia - Mindx
https://drive.google.com/file/d/1xf2AlF46aYcetHmUlktdbYdIFpAJpqMD/view', '2026-11-11T15:00:00', 326),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwbv0phy0m1', '2026-11-11', 'Chi', 35000, 'Tiền mặt', '', 'Ăn uống', 'Ăn trưa', 'SPF - Bún BÒ 571', '2026-11-11T15:31:00', 327),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwdpumta0o0', '2026-11-11', 'Chi', 45000, 'MoMo', '', 'Mua sắm', 'Đi chợ/siêu thị', 'BHX Nước Xả - Sting
https://drive.google.com/file/d/1_fPfybN8oe_n0c72oKHmDAdgFMNtyVFo/view', '2026-11-11T20:58:00', 328),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwdpw7ag0cl', '2026-11-12', 'Thu', 333, 'MoMo', '', 'Đầu tư & lãi', 'Tiền Lãi', 'Tiền Lời Túi Thần Tài 11/11/2026', '2026-11-12T02:57:00', 329),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwdpwq2k0gq', '2026-11-12', 'Chi', 120000, 'MoMo', '', 'Đi lại', 'Gửi xe', 'Thẻ Xe - Genpacific
https://drive.google.com/file/d/1zTu9v5ybEykvchFe_9-f9cJ9a93QYwz6/view', '2026-11-12T10:39:00', 330),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwehnpin0z4', '2026-11-12', 'Chi', 7000, 'Vietcombank', '', 'Ăn uống', 'Ăn trưa', 'ShopeeFood - Bún thịt nướng Kiều Bảo
https://drive.google.com/file/d/14e1Ctdxw5m1u6ugTykGj30vZubrLkvL-/view', '2026-11-12T11:03:00', 331),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmweh63lb0lp', '2026-11-12', 'Chi', 40000, 'MoMo', '', 'Ăn uống', 'Ăn tối', 'Mindx -- Bún Đậu
https://drive.google.com/file/d/1XWcu01sKJZaMhjYC7Phk22ziKYENOnsA/view', '2026-11-12T21:00:00', 332),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwdpyayi0cw', '2026-11-12', 'Chi', 80000, 'Tiền mặt', '', 'Đi lại', 'Xăng xe', '', '2026-11-12T22:44:00', 333),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwdpxilq0a9', '2026-11-12', 'Chi', 12000, 'MoMo', '', 'Ăn uống', 'Ăn trưa', 'Tạp Hóa - STing + OreO
https://drive.google.com/file/d/18pogtna_QB7DmgLS8EITUD4rSggGqDJ2/view', '2026-11-12T22:44:00', 334),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwdpynx00c8', '2026-11-12', 'Chi', 15000, 'Tiền mặt', '', 'Ăn uống', 'Drink', 'Nước Cam Hương Lộ 3', '2026-11-12T22:45:00', 335),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwegss330qm', '2026-11-13', 'Thu', 318, 'MoMo', '', 'Đầu tư & lãi', 'Tiền Lãi', 'Tiền Lời Túi Thần Tài 12/11/2026
https://drive.google.com/file/d/1kGM7THQEPaGskKGc8sELNRg9svxrzVpz/view', '2026-11-13T03:05:00', 336),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwegos7f090', '2026-11-13', 'Chi', 35000, 'MoMo', '', 'Sức khỏe', 'Pharmacity', 'Long Châu - Vaselin
https://drive.google.com/file/d/11nFvf08CjIeAmw_4iYxSSj3qK0Nu0JvK/view', '2026-11-13T09:44:00', 337),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwegr69o0cr', '2026-11-13', 'Chi', 38000, 'MoMo', '', 'Ăn uống', 'Ăn trưa', 'ShopeeFood - Bún Bò Huế 581
https://drive.google.com/file/d/1fs0hwDLmWViY7Z-cpzl0JAcQDYPBcmZy/view', '2026-11-13T11:15:00', 338),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwes479t0ja', '2026-11-13', 'Chi', 31000, 'MoMo', '', 'Ăn uống', 'Drink', 'Ngô Gia - Mindx', '2026-11-13T16:33:00', 339),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwg1bbnu0sf', '2026-11-13', 'Chi', 25000, 'Tiền mặt', '', 'Ăn uống', 'Ăn trưa', 'Hủ Tiếu Dương Đức Hiền', '2026-11-13T19:00:00', 340),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwg1bw350hq', '2026-11-14', 'Chi', 30000, 'MoMo', '', 'Ăn uống', 'Drink', 'Tam Hảo', '2026-11-14T13:38:00', 341),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwg1dsht0v1', '2026-11-14', 'Chuyển khoản', 81000, 'MoMo', 'Vietcombank', '', '', '', '2026-11-14T13:40:00', 342),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwg1dly90s5', '2026-11-14', 'Chuyển khoản', 80000, 'MoMo', 'Tiền mặt', '', '', '', '2026-11-14T13:40:00', 343),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwg1e4cy0fl', '2026-11-14', 'Điều chỉnh', -72718, 'MoMo', '', '', '', 'Chênh lệch không xác định (cân đối)', '2026-11-14T13:41:07', 344),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwg2gmvu0r2', '2026-11-14', 'Chi', 1930000, 'Vietcombank', '', 'Trả nợ', 'Trả nợ', 'MCredit
https://drive.google.com/file/d/1oWNB7M97szmehiKrtsQwHHjvwYrke1xs/view
https://drive.google.com/file/d/1ryP53ekxMSZq7Bu26o0VerbAbBuxG_Sg/view', '2026-11-14T14:10:00', 345),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwh8q5rh08y', '2026-11-14', 'Chi', 34000, 'Tiền mặt', '', 'Ăn uống', 'Ăn tối', 'MindX Cá Viên', '2026-11-14T21:00:00', 346),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwhyu7na0cf', '2026-11-14', 'Chi', 15000, 'Tiền mặt', '', 'Ăn uống', 'Drink', 'Nước Cam Hương Lộ 3', '2026-11-14T22:00:00', 347),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwhyud9d0nr', '2026-11-15', 'Chi', 30000, 'Tiền mặt', '', 'Ăn uống', 'Ăn trưa', 'Hủ Tiếu - ĐS4', '2026-11-15T11:00:00', 348),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwhywvoe0gm', '2026-11-15', 'Chi', 80000, 'MoMo', '', 'Mua sắm', 'Đồ điện tử, công nghệ', 'Xương Rồng', '2026-11-15T22:00:00', 349),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwhyvh720of', '2026-11-15', 'Chi', 20000, 'MoMo', '', 'Ăn uống', 'Ăn tối', 'Cơm Chay - Lê Trọng Tấn', '2026-11-15T22:05:00', 350),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwhyw9xy04', '2026-11-15', 'Chi', 35000, 'MoMo', '', 'Ăn uống', 'Drink', 'Tam Hảo', '2026-11-15T22:06:00', 351),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwhyxmpa0y2', '2026-11-15', 'Chi', 18000, 'Vietcombank', '', 'Mua sắm', 'Tạp Hóa', 'ÂBA', '2026-11-15T22:07:00', 352),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwimtngg0hc', '2026-11-16', 'Thu', 56, 'MoMo', '', 'Đầu tư & lãi', 'Tiền Lãi', 'Tiền Lời Túi Thần Tài 15/11/2026
https://drive.google.com/file/d/1kGM7THQEPaGskKGc8sELNRg9svxrzVpz/view', '2026-11-16T04:46:00', 353),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwin6h7r0m', '2026-11-16', 'Thu', 50000, 'Tiền mặt', '', 'Thu khác', 'Thu khác', 'Mót Túi Quần', '2026-11-16T09:26:00', 354),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwin8iob0em', '2026-11-16', 'Chuyển khoản', 1929929, 'MoMo', 'Vietcombank', '', '', '', '2026-11-16T09:27:00', 355),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwin89o30ds', '2026-11-16', 'Chuyển khoản', 120000, 'Tiền mặt', 'Vietcombank', '', '', '', '2026-11-16T09:27:00', 356),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwin8tzb03u', '2026-11-16', 'Điều chỉnh', 1071, 'Vietcombank', '', '', '', 'Chênh lệch không xác định (cân đối)', '2026-11-16T09:28:01', 357),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwog6p170hq', '2026-11-16', 'Chi', 125800, 'Vietcombank', '', 'Mua sắm', 'Shopee', 'Túi Chéo - Shopee - MindX Behind Teacher', '2026-11-16T14:00:00', 358),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwke8y3a0z8', '2026-11-16', 'Chi', 50000, 'MoMo', '', 'Ăn uống', 'Drink', 'Nước Cam x Grab', '2026-11-16T22:00:00', 359),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwke7jib0yc', '2026-11-16', 'Chi', 68000, 'MoMo', '', 'Đi lại', 'Taxi/Grab/xe buýt', 'SAY CHILL -TEACHER BEHIND TEACHER', '2026-11-16T22:00:00', 360),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwkealmg0fr', '2026-11-17', 'Chi', 40000, 'Tiền mặt', '', 'Ăn uống', 'Ăn trưa', 'BÚN BÒ _ QL1', '2026-11-17T11:00:00', 361),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwkebkam0lm', '2026-11-17', 'Chi', 35618, 'Vietcombank', '', 'Ăn uống', 'Drink', 'MindX - SUNDAY BASIC _ Kem Trứng Nướng', '2026-11-17T14:53:00', 362),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwlgckcg0pu', '2026-11-17', 'Chi', 15000, 'Tiền mặt', '', 'Ăn uống', 'Drink', 'Nước Cam Hương Lộ 3', '2026-11-17T21:00:00', 363),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwlgbfhs0e3', '2026-11-18', 'Chi', 45000, 'MoMo', '', 'Ăn uống', 'Ăn trưa', 'Bò Kho - QL1
https://drive.google.com/file/d/18tWNdiQQuZy3CnrcZ_MzVhbqpsoujL3G/view', '2026-11-18T08:37:00', 364),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwogg4sj0nn', '2026-11-18', 'Thu', 300000, 'Vietcombank', '', 'Lương', 'Gia Đình', 'Ba', '2026-11-18T09:23:00', 365),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwqb662n0me', '2026-11-18', 'Chi', 37783, 'Vietcombank', '', 'Ăn uống', 'Drink', 'MindX - Grab - Tee Station', '2026-11-18T14:02:00', 366),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwog4ljy0xf', '2026-11-18', 'Chi', 32000, 'Vietcombank', '', 'Ăn uống', 'Ăn tối', 'Cơm Gà Thạch Lam', '2026-11-18T20:00:00', 367),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwogetur07', '2026-11-18', 'Chi', 14000, 'Vietcombank', '', 'Ăn uống', 'Drink', 'Ministop - Nước', '2026-11-18T22:11:00', 368),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwoge7rv0vh', '2026-11-18', 'Chi', 7000, 'Tiền mặt', '', 'Nhà cửa', 'Thuê nhà', 'ĐK Tạm Trú', '2026-11-18T22:44:00', 369),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwog5lf805v', '2026-11-19', 'Chi', 32000, 'Vietcombank', '', 'Đi lại', 'Sữa Xe', 'Rửa Xe _ Hương Lộ 3', '2026-11-19T09:00:00', 370),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwogd0500s0', '2026-11-19', 'Chi', 32000, 'Vietcombank', '', 'Ăn uống', 'Ăn sáng', 'Cơm Chay _ Hương Lộ 3', '2026-11-19T10:00:00', 371),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwog29ur0yk', '2026-11-19', 'Chi', 12000, 'MoMo', '', 'Ăn uống', 'Drink', 'Sữa Đậu Đen - Bờ Bao Tân Thắng', '2026-11-19T10:00:00', 372),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwog2uok0i3', '2026-11-19', 'Chi', 15000, 'MoMo', '', 'Ăn uống', 'Drink', 'Sữa Đậu Đen - Bờ Bao Tân Thắng (Tối)', '2026-11-19T20:00:00', 373),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwog363n033', '2026-11-19', 'Chi', 30000, 'Vietcombank', '', 'Ăn uống', 'Ăn tối', 'Cơm Sườn Chả Lê Trọng Tấn', '2026-11-19T21:00:00', 374),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwog9s2r0au', '2026-11-20', 'Thu', 38, 'MoMo', '', 'Đầu tư & lãi', 'Tiền Lãi', 'Tiền Lời Túi Thần Tài 19/11/2026', '2026-11-20T10:59:00', 375),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwog3ymz0v6', '2026-11-20', 'Chi', 38000, 'Tiền mặt', '', 'Ăn uống', 'Ăn trưa', 'SPF _ Bún Bò', '2026-11-20T11:00:00', 376),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwoisadv0h3', '2026-11-20', 'Chi', 38000, 'Tiền mặt', '', 'Ăn uống', 'Ăn trưa', 'SPF _ Bún Bò', '2026-11-20T12:09:00', 377),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwomtoym0ek', '2026-11-20', 'Chi', 25985, 'MoMo', '', 'Ăn uống', 'Drink', 'Grab - GrabFood
https://drive.google.com/file/d/1HMmzka6L9gJC9yHwU36IsLTFBZwbpMtS/view', '2026-11-20T13:53:00', 378),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwqaw1rm0uy', '2026-11-20', 'Chi', 25985, 'Vietcombank', '', 'Ăn uống', 'Drink', 'Ngô Gia - Grab MindX -', '2026-11-20T14:05:00', 379),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwqaioag08', '2026-11-20', 'Chi', 30000, 'MoMo', '', 'Ăn uống', 'Ăn tối', 'Cơm Tấm Lê Trọng Tấn', '2026-11-20T17:53:00', 380),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwqahjaf0ds', '2026-11-21', 'Chi', 20000, 'Tiền mặt', '', 'Ăn uống', 'Ăn sáng', 'Xôi Đường Số 4', '2026-11-21T09:00:00', 381),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Dspfxch_0', '2026-11-21', 'Điều chỉnh', -23000, 'Tiền mặt', '', '', '', 'Cho vay Thầy Khải', '2026-11-21T10:30:00', 382),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'D6lcolt_0', '2026-11-21', 'Điều chỉnh', -23000, 'Tiền mặt', '', '', '', 'Cho vay Thầy Thành', '2026-11-21T10:30:00', 383),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'D9tz4oo_0', '2026-11-21', 'Điều chỉnh', -23000, 'Tiền mặt', '', '', '', 'Cho vay C Nhi', '2026-11-21T10:31:00', 384),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwqai4670o7', '2026-11-21', 'Chi', 15000, 'MoMo', '', 'Ăn uống', 'Drink', 'Nước Cam HL3', '2026-11-21T17:53:00', 385),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwqaz92g0mg', '2026-11-21', 'Thu', 35, 'MoMo', '', 'Đầu tư & lãi', 'Tiền Lãi', 'Tiền Lời Túi Thần Tài 20/11/2026', '2026-11-21T18:06:00', 386),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwqnn1uk0sz', '2026-11-21', 'Chi', 23000, 'Tiền mặt', '', 'Ăn uống', 'Ăn vặt', 'Mindx Bánh Tráng', '2026-11-21T21:00:00', 387),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwqp3fc10s3', '2026-11-22', 'Chi', 14000, 'MoMo', '', 'Ăn uống', 'Drink', 'Ministop _
https://drive.google.com/file/d/1jjiuKrLVAsp9bgI0gaL7l_pz0qcCeaCg/view
https://drive.google.com/file/d/1vHFzW9Js5r-2csjGgZAecT6Amvd4WMtk/view', '2026-11-22T00:41:00', 388),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwsndjst0b4', '2026-11-22', 'Chi', 25000, 'Tiền mặt', '', 'Ăn uống', 'Ăn trưa', 'Bánh Mì - Quang Trung', '2026-11-22T09:29:00', 389),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwsqthgu0ud', '2026-11-22', 'Chi', 20000, 'Vietcombank', '', 'Mua sắm', 'Vé số', 'Viettlot', '2026-11-22T11:05:00', 390),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwsncqhr0lr', '2026-11-22', 'Chi', 31000, 'Tiền mặt', '', 'Ăn uống', 'Drink', 'Ngô Gia - Grab MindX -', '2026-11-22T21:00:00', 391),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwsoayf90vp', '2026-11-23', 'Chi', 50000, 'Tiền mặt', '', 'Đi lại', 'Xăng xe', '', '2026-11-23T09:55:00', 392),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwt79vs10vo', '2026-11-23', 'Chi', 66000, 'MoMo', '', 'Ăn uống', 'Ăn tối', 'Bún Bò + Ngô Gia
https://drive.google.com/file/d/1g0PcJYzzkw5lww4GojMWthSEeyle0fyk/view
https://drive.google.com/file/d/1TOX7wrvrqbLDJ45vCFvXZ-2aiHkybeAn/view
https://drive.google.com/file/d/13bopDO6EBHZqxLgHwaLEZsRWRVct6sPW/view', '2026-11-23T18:46:00', 393),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwuthzek0z8', '2026-11-23', 'Chi', 20000, 'Vietcombank', '', 'Mua sắm', 'Vé số', 'Viettlot', '2026-11-23T21:56:00', 394),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwuqngnz0jg', '2026-11-24', 'Chi', 32000, 'MoMo', '', 'Ăn uống', 'Ăn trưa', 'Cơm Gà Thạch Lam
https://drive.google.com/file/d/1R-MAixNFyARchjp0FACt4it9UXc75wTf/view', '2026-11-24T10:00:00', 395),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Daj1nzb_0', '2026-11-24', 'Điều chỉnh', -200000, 'MoMo', '', '', '', 'Cho vay Thảo
https://drive.google.com/file/d/1OcaETSiBi2Qjm2BK2k5DfDxaSRzk45vX/view', '2026-11-24T21:55:00', 396),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwutk67i05b', '2026-11-24', 'Thu', 35, 'MoMo', '', 'Đầu tư & lãi', 'Tiền Lãi', 'Tiền Lời Túi Thần Tài 23/11/2026', '2026-11-24T21:58:00', 397),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwutpp3u07d', '2026-11-24', 'Chuyển khoản', 145000, 'Tiền mặt', 'MoMo', '', '', '', '2026-11-24T22:02:00', 398),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwuttp9g0s8', '2026-11-24', 'Điều chỉnh', -122000, 'Tiền mặt', '', '', '', 'Chênh lệch không xác định (cân đối)', '2026-11-24T22:05:30', 399),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwuttp9g1fe', '2026-11-24', 'Điều chỉnh', 963, 'MoMo', '', '', '', 'Chênh lệch không xác định (cân đối)', '2026-11-24T22:05:32', 400),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwvfqohw0j9', '2026-11-25', 'Thu', 500000, 'Tiền mặt', '', 'Lương', 'Gia Đình', 'Ba', '2026-11-25T08:18:00', 401),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwwyfn0u0yg', '2026-11-25', 'Chi', 36200, 'Vietcombank', '', 'Ăn uống', 'Ăn trưa', 'SPF - Kiều Bảo
https://drive.google.com/file/d/1_VvmIQlK1EIaE8l4lBbfVj4P-y5FNBHa/view
https://drive.google.com/file/d/1AxyjA07GGahUhJHamnR4ntJyuom79NUN/view', '2026-11-25T11:00:00', 402),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwwyhteo0hs', '2026-11-25', 'Chi', 35000, 'MoMo', '', 'Ăn uống', 'Ăn trưa', 'Bún Bò_ Xuân Thức', '2026-11-25T21:00:00', 403),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwwygwx40zq', '2026-11-25', 'Chi', 35000, 'Tiền mặt', '', 'Ăn uống', 'Drink', 'TAM HẢO', '2026-11-25T21:00:00', 404),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwwyjqck0d', '2026-11-26', 'Chi', 90000, 'Tiền mặt', '', 'Đi lại', 'Xăng xe', 'Xăng _ Petro LTT + Vé Số', '2026-11-26T07:00:00', 405),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwwyifxr0n7', '2026-11-26', 'Chi', 10000, 'Tiền mặt', '', 'Ăn uống', 'Ăn sáng', 'Đậu Hũ Nóng', '2026-11-26T09:00:00', 406),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwwymgp10f9', '2026-11-26', 'Thu', 6, 'MoMo', '', 'Đầu tư & lãi', 'Tiền Lãi', 'Tiền Lời TTT', '2026-11-26T09:55:00', 407),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwwynf460lf', '2026-11-26', 'Thu', 3, 'Vietcombank', '', 'Đầu tư & lãi', 'Tiền Lãi', 'Tiền Lời TTT', '2026-11-26T09:56:00', 408),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwwza2ri0lc', '2026-11-26', 'Điều chỉnh', -52000, 'Tiền mặt', '', '', '', 'Chênh lệch không xác định (cân đối)', '2026-11-26T10:13:44', 409),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwwza2ri1vi', '2026-11-26', 'Điều chỉnh', -25617, 'Vietcombank', '', '', '', 'Chênh lệch không xác định (cân đối)', '2026-11-26T10:13:46', 410),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwwza2ri2jj', '2026-11-26', 'Điều chỉnh', 9812, 'MoMo', '', '', '', 'Chênh lệch không xác định (cân đối)', '2026-11-26T10:13:48', 411),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwyzx0qa0a0', '2026-11-26', 'Chi', 38000, 'Tiền mặt', '', 'Ăn uống', 'Drink', 'Ngô Gia MindX', '2026-11-26T14:00:00', 412),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwyzy8s60us', '2026-11-27', 'Chi', 40000, 'Tiền mặt', '', 'Ăn uống', 'Ăn trưa', 'Bún Bò QL1', '2026-11-27T11:00:00', 413),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmx0d9dxx0l1', '2026-11-27', 'Chi', 25000, 'Tiền mặt', '', 'Ăn uống', 'Drink', 'Ngô Gia', '2026-11-27T20:00:00', 414),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwyzz6fw0nr', '2026-11-27', 'Chi', 30000, 'Tiền mặt', '', 'Ăn uống', 'Ăn tối', 'Bánh Canh Xuân Thức', '2026-11-27T20:00:00', 415),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmwyzyuic07t', '2026-11-27', 'Thu', 2000000, 'Tiền mặt', '', 'Lương', 'Gia Đình', 'Anh Hai', '2026-11-27T20:08:00', 416),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmx0d9vb802c', '2026-11-28', 'Chi', 4000, 'Tiền mặt', '', 'Ăn uống', 'Ăn trưa', 'Bún Bò QL1', '2026-11-28T19:08:00', 417),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmx0dbe0h03o', '2026-11-28', 'Thu', 5, 'MoMo', '', 'Đầu tư & lãi', 'Tiền Lãi', 'Tiền Lời TTT', '2026-11-28T19:09:00', 418),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmx0daieq0r6', '2026-11-28', 'Chi', 29125, 'MoMo', '', 'Ăn uống', 'Drink', 'Grab - MindX - Trà', '2026-11-28T19:09:00', 419),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmx7d8ehy0y5', '2026-12-01', 'Điều chỉnh', 200000, 'Ví Tạm', '', '', '', 'Điều Chỉnh Số Dư T12', '2026-12-01T00:00:00', 420),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmx7d82jb07y', '2026-12-01', 'Điều chỉnh', 142010, 'Vietcombank', '', '', '', 'Điều Chỉnh Số Dư T12', '2026-12-01T00:00:00', 421),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmx7d7dsw0tk', '2026-12-01', 'Điều chỉnh', -1826000, 'Tiền mặt', '', '', '', 'Điều Chỉnh Số Dư T12', '2026-12-01T00:00:00', 422),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmx7d7qoc03', '2026-12-01', 'Điều chỉnh', 1540255, 'MoMo', '', '', '', 'Điều Chỉnh Số Dư T12', '2026-12-01T00:00:00', 423),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmx6taurl0qq', '2026-12-01', 'Chi', 20000, 'MoMo', '', 'Ăn uống', 'Ăn tối', 'Bánh Mì Nướng', '2026-12-01T07:23:00', 424),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmx6tapy408v', '2026-12-01', 'Chi', 40000, 'MoMo', '', 'Ăn uống', 'Ăn trưa', 'Bún Boà QL1', '2026-12-01T07:23:00', 425),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmx6tbjgm0b9', '2026-12-01', 'Chi', 15000, 'Tiền mặt', '', 'Mua sắm', 'Tạp Hóa', 'Clear', '2026-12-01T07:24:00', 426),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmx6t9pms0rs', '2026-12-02', 'Chi', 40000, 'MoMo', '', 'Ăn uống', 'Ăn sáng', 'Bún Boà QL1', '2026-12-02T07:23:00', 427),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmx7cgpgy0y4', '2026-12-03', 'Chi', 30000, 'Tiền mặt', '', 'Ăn uống', 'Ăn sáng', 'Xôi+ Sting', '2026-12-03T16:20:00', 428),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmx7cg9830me', '2026-12-03', 'Chi', 140000, 'MoMo', '', 'Mua sắm', 'Shopee', 'Nước Giặt', '2026-12-03T16:20:00', 429),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmx7m571t07h', '2026-12-03', 'Chi', 35000, 'Tiền mặt', '', 'Ăn uống', 'Ăn tối', 'Bún Bò', '2026-12-03T20:51:00', 430),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmx8fy2jt0cd', '2026-12-03', 'Chi', 33000, 'Tiền mặt', '', 'Ăn uống', 'Drink', 'Ngô Gia', '2026-12-03T22:00:00', 431),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmxa3q97c0wo', '2026-12-04', 'Chuyển khoản', 200000, 'Ví Tạm', 'Tiền mặt', '', '', '', '2026-12-04T00:00:00', 432),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmx8vtxa60dm', '2026-12-04', 'Chi', 70000, 'Tiền mặt', '', 'Đi lại', 'Xăng xe', '', '2026-12-04T18:10:00', 433),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmxa3qlqo0st', '2026-12-05', 'Thu', 2000000, 'Tiền mặt', '', 'Lương', 'Gia Đình', 'Ba', '2026-12-05T07:00:00', 434),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmxa3s3ue0zz', '2026-12-05', 'Chi', 515000, 'MoMo', '', 'Mua sắm', 'Shopee', 'BHA - 2ĐƠN(TRÙNG) 280K
SHOPEE The Ordinary 95K
SỮA TẮM 130K
https://drive.google.com/file/d/1LoJyXlrId0ByRNMSP3T9EKP_aNp8C32F/view
https://drive.google.com/file/d/11arvkpF3T-XIYrGLmtqIe1YH4qpmM1S0/view
https://drive.google.com/file/d/1rfXqAsp2xiiR5dXD1LKCftBUSggUoSBo/view', '2026-12-05T14:40:00', 435),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmxafuwiy0q1', '2026-12-05', 'Chi', 35000, 'Tiền mặt', '', 'Ăn uống', 'Ăn tối', 'Phá Lấu Chay - 35k Quang Trung', '2026-12-05T20:18:00', 436),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmxbf8m2x05o', '2026-12-06', 'Chi', 48000, 'Tiền mặt', '', 'Ăn uống', 'Ăn trưa', 'Mì Cay', '2026-12-06T12:49:00', 437),
	('3b1c55f6-e33f-44a8-82f6-31de14b41727', 'Gmxbvpwqd0rd', '2026-12-06', 'Chi', 32000, 'Tiền mặt', '', 'Ăn uống', 'Drink', 'Nước Cam + Nước Dừa', '2026-12-06T20:30:00', 438);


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
	('sntE_p3eJ6HWupOlhLeJSB7nQBsCeVo8QvATyrUldu4', '219992a8-2ab1-4686-9a26-e447ee0ed06b', 'reg', '2026-12-07 03:56:15.662661+00'),
	('YSQAMKd3fPa_Fj0SOTynDThEWO0l9HDtkupgQX6P1oM', '219992a8-2ab1-4686-9a26-e447ee0ed06b', 'reg', '2026-12-07 03:56:15.948941+00'),
	('jEc_VayjZ3jS09KKbupLW3Nz6TWf6CnG4Il9smsLTIo', '219992a8-2ab1-4686-9a26-e447ee0ed06b', 'reg', '2026-12-07 03:56:15.963076+00'),
	('8zr60Hbmq-Cqarx_mhi_5T9-oC2Aqi5vHxzmV1_gKqk', '219992a8-2ab1-4686-9a26-e447ee0ed06b', 'reg', '2026-12-07 03:56:16.341019+00'),
	('xQ33JmHXBhfTyEiB_81OSU4gOl9GFATb1StqyEQHCw0', '219992a8-2ab1-4686-9a26-e447ee0ed06b', 'reg', '2026-12-07 03:56:16.349622+00'),
	('MxvicsS5GjY0vu8QFWc26hcCNU53xW1rh25iyNkCkfY', '219992a8-2ab1-4686-9a26-e447ee0ed06b', 'reg', '2026-12-07 03:56:16.493583+00'),
	('2AqkLcVvihTszqqzVSsevzEq1b3Hl886Vjun8_QIFtY', '219992a8-2ab1-4686-9a26-e447ee0ed06b', 'reg', '2026-12-07 03:56:16.49442+00'),
	('RxEhXiWW82LtNyjYlcSWINXdqcz1hJRq_2xCNpIgBKs', '219992a8-2ab1-4686-9a26-e447ee0ed06b', 'reg', '2026-12-07 03:56:16.614201+00'),
	('RcFiryva_8388Gh7rlhCburkrNRH4kOSHet9tR8u7Qg', '219992a8-2ab1-4686-9a26-e447ee0ed06b', 'reg', '2026-12-07 03:56:16.626725+00'),
	('grBzHXIssRi2q1mC2yLYFtGD7Q293_RilKmEmc8rU5w', '219992a8-2ab1-4686-9a26-e447ee0ed06b', 'reg', '2026-12-07 03:56:16.883083+00'),
	('5-68shIAtNBJ99zDvb0mW0oqLekuYfP1NlKxocDiuOM', '219992a8-2ab1-4686-9a26-e447ee0ed06b', 'reg', '2026-12-07 03:56:17.226435+00'),
	('T2gkwfwg0z0IZ5GlgLjwfZZ2BuyNwy2Vqpx0fhN6stw', '219992a8-2ab1-4686-9a26-e447ee0ed06b', 'reg', '2026-12-07 03:56:17.265755+00'),
	('VRBPkzbeM6slI84KAw65CxQRH62Bx7QD2WLroZcbu-s', '219992a8-2ab1-4686-9a26-e447ee0ed06b', 'reg', '2026-12-07 03:56:17.592579+00'),
	('m0hLjgpoWlBz-G6AcKfqfuTNEaBMniXI4IG8fAQ7QNo', '219992a8-2ab1-4686-9a26-e447ee0ed06b', 'reg', '2026-12-07 03:56:17.806884+00'),
	('TD9Pf2R7MqwJi5Orqlk9dJhUdZAk9pCSVX8H5YO7gck', '219992a8-2ab1-4686-9a26-e447ee0ed06b', 'reg', '2026-12-07 03:56:17.899325+00'),
	('ygnL12keKU17c2eAowTp4Htjlbr8OMWtRtczBeNy8jI', '219992a8-2ab1-4686-9a26-e447ee0ed06b', 'reg', '2026-12-07 03:56:18.12058+00'),
	('0zJOnyUyMN0_HRPsfQjpFJ_pX4myeadBrLkef2nEFug', '219992a8-2ab1-4686-9a26-e447ee0ed06b', 'reg', '2026-12-07 03:56:18.1462+00'),
	('zvXcxskMt_tB8ymriO5jeBwps0tnzZT6FoLERoYVYQg', '219992a8-2ab1-4686-9a26-e447ee0ed06b', 'reg', '2026-12-07 03:56:18.65857+00'),
	('DblbPN9TLLj-is1qs3eFz7qtZXmwfzXTaudJMYMaPxw', '219992a8-2ab1-4686-9a26-e447ee0ed06b', 'reg', '2026-12-07 03:56:18.663406+00'),
	('7OCjwjbo7rBPgSQJkJUJnJD2A8GwlRR1bCRZ5AqSU0s', '219992a8-2ab1-4686-9a26-e447ee0ed06b', 'reg', '2026-12-07 03:56:18.921066+00');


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

SELECT pg_catalog.setval('"auth"."refresh_tokens_id_seq"', 5, true);


--
-- Name: accounts_seq_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('"public"."accounts_seq_seq"', 7, true);


--
-- Name: categories_seq_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('"public"."categories_seq_seq"', 153, true);


--
-- Name: limits_seq_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('"public"."limits_seq_seq"', 6, true);


--
-- Name: login_events_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('"public"."login_events_id_seq"', 9, true);


--
-- Name: transactions_seq_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('"public"."transactions_seq_seq"', 438, true);


--
-- Name: trash_seq_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('"public"."trash_seq_seq"', 1, false);


--
-- PostgreSQL database dump complete
--

-- \unrestrict Sr3iIv8fSsFcHLxsWn9ybIfwffFILF84tLOQfZZuaUxdwLmN3uQpnfPAFtzQaTx

RESET ALL;
