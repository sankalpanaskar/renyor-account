-- Demo seed data for local recovery/testing.
-- Login:
--   email: superadmin@example.com
--   password: 1234567

INSERT INTO packages (
  id,
  package_name,
  package_type,
  package_details,
  base_price,
  offer_price,
  final_price,
  package_period,
  status
) VALUES (
  1,
  'Demo Package',
  'demo',
  'Demo package for restored local database',
  0.00,
  0.00,
  0.00,
  365,
  1
) ON DUPLICATE KEY UPDATE
  package_name = VALUES(package_name),
  package_type = VALUES(package_type),
  package_details = VALUES(package_details),
  package_period = VALUES(package_period),
  status = VALUES(status);

INSERT INTO tenants (
  id,
  package_id,
  name,
  industry,
  email,
  phone,
  website,
  address,
  city,
  state,
  country,
  pin,
  pan,
  gst,
  is_active,
  status
) VALUES (
  1,
  1,
  'Demo Company',
  'Software',
  'company@example.com',
  '9999999999',
  'https://example.com',
  'Demo Address',
  'Kolkata',
  'West Bengal',
  'India',
  '700001',
  'ABCDE1234F',
  '19ABCDE1234F1Z5',
  1,
  1
) ON DUPLICATE KEY UPDATE
  package_id = VALUES(package_id),
  name = VALUES(name),
  email = VALUES(email),
  is_active = VALUES(is_active),
  status = VALUES(status);

INSERT INTO subscriptions (
  tenant_id,
  package_id,
  start_date,
  end_date,
  amount,
  payment_status,
  payment_method,
  transaction_id,
  invoice_id,
  status
) VALUES (
  1,
  1,
  CURRENT_DATE(),
  DATE_ADD(CURRENT_DATE(), INTERVAL 365 DAY),
  0.00,
  'paid',
  'NA',
  'NA',
  'NA',
  1
);

INSERT INTO roles (
  id,
  tenant_id,
  role_name,
  remarks,
  status
) VALUES (
  1,
  1,
  'Super Admin',
  'Demo tenant super admin role',
  1
) ON DUPLICATE KEY UPDATE
  tenant_id = VALUES(tenant_id),
  role_name = VALUES(role_name),
  remarks = VALUES(remarks),
  status = VALUES(status);

INSERT INTO users (
  id,
  tenant_id,
  role_id,
  name,
  email,
  phone,
  password,
  is_system_super_admin,
  is_company_super_admin,
  status
) VALUES (
  1,
  1,
  1,
  'Demo Super Admin',
  'superadmin@example.com',
  '9999999999',
  '$2b$10$QsKLDrI3.htFbRkTYB/C4uKy7qqsytfZkoCSUAkktH0IvNijejBNu',
  1,
  1,
  1
) ON DUPLICATE KEY UPDATE
  tenant_id = VALUES(tenant_id),
  role_id = VALUES(role_id),
  name = VALUES(name),
  phone = VALUES(phone),
  password = VALUES(password),
  is_system_super_admin = VALUES(is_system_super_admin),
  is_company_super_admin = VALUES(is_company_super_admin),
  status = VALUES(status);

INSERT INTO menu_modules (id, menu_name, parent_id, menu_pic, link, status) VALUES
  (1, 'Sales', 0, NULL, NULL, 1),
  (2, 'Customers', 1, NULL, '/customers', 1),
  (3, 'Vendors', 1, NULL, '/vendors', 1),
  (4, 'Items', 1, NULL, '/items', 1),
  (5, 'Invoices', 1, NULL, '/invoices', 1),
  (6, 'Quotations', 1, NULL, '/quotations', 1),
  (7, 'Sales Orders', 1, NULL, '/sales-orders', 1),
  (8, 'Settings', 0, NULL, NULL, 1),
  (9, 'Document Number Settings', 8, NULL, '/document-number-settings', 1),
  (10, 'Document Format Settings', 8, NULL, '/document-format-settings', 1),
  (11, 'Roles', 8, NULL, '/roles', 1),
  (12, 'Users', 8, NULL, '/users', 1)
ON DUPLICATE KEY UPDATE
  menu_name = VALUES(menu_name),
  parent_id = VALUES(parent_id),
  menu_pic = VALUES(menu_pic),
  link = VALUES(link),
  status = VALUES(status);

INSERT INTO package_modules (package_id, menu_id, parent_menu_id, status) VALUES
  (1, 2, 1, 1),
  (1, 3, 1, 1),
  (1, 4, 1, 1),
  (1, 5, 1, 1),
  (1, 6, 1, 1),
  (1, 7, 1, 1),
  (1, 9, 8, 1),
  (1, 10, 8, 1),
  (1, 11, 8, 1),
  (1, 12, 8, 1);

INSERT INTO role_menu_access (
  tenant_id,
  role_id,
  menu_id,
  can_view,
  can_create,
  can_edit,
  can_delete,
  status
)
SELECT
  1,
  1,
  id,
  1,
  1,
  1,
  1,
  1
FROM menu_modules
WHERE id BETWEEN 1 AND 12
ON DUPLICATE KEY UPDATE
  can_view = VALUES(can_view),
  can_create = VALUES(can_create),
  can_edit = VALUES(can_edit),
  can_delete = VALUES(can_delete),
  status = VALUES(status);

INSERT INTO document_number_settings (
  document_type,
  `type`,
  prefix,
  current_number,
  suffix,
  increment_by,
  tenant_id,
  user_id
) VALUES
  ('invoice', 'auto', 'INV-', '1', '', 1, 1, 1),
  ('quotation', 'auto', 'QTN-', '1', '', 1, 1, 1),
  ('salesorder', 'auto', 'SO-', '1', '', 1, 1, 1),
  ('SalesOrder', 'auto', 'SO-', '1', '', 1, 1, 1)
ON DUPLICATE KEY UPDATE
  `type` = VALUES(`type`),
  prefix = VALUES(prefix),
  current_number = VALUES(current_number),
  suffix = VALUES(suffix),
  increment_by = VALUES(increment_by),
  user_id = VALUES(user_id);
