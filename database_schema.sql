-- Updated MySQL schema for multi-tenant-rbac-api
-- Verified against current raw SQL usage in src/ on 2026-08-17.
-- Run this on an empty database selected by DB_NAME.

SET FOREIGN_KEY_CHECKS = 0;

CREATE TABLE IF NOT EXISTS packages (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  package_name VARCHAR(150) NOT NULL,
  package_type VARCHAR(100) NULL,
  package_details TEXT NULL,
  base_price DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  offer_price DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  final_price DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  package_period INT NOT NULL DEFAULT 30,
  status TINYINT NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS tenants (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  package_id BIGINT UNSIGNED NULL,
  name VARCHAR(150) NOT NULL,
  logo VARCHAR(500) NULL,
  industry VARCHAR(150) NULL,
  email VARCHAR(190) NOT NULL,
  phone VARCHAR(50) NULL,
  website VARCHAR(255) NULL,
  address TEXT NULL,
  city VARCHAR(100) NULL,
  state VARCHAR(100) NULL,
  country VARCHAR(100) NULL,
  pin VARCHAR(30) NULL,
  pan VARCHAR(50) NULL,
  gst VARCHAR(50) NULL,
  is_active TINYINT NOT NULL DEFAULT 1,
  status TINYINT NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_tenants_package_id (package_id),
  KEY idx_tenants_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS subscriptions (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  tenant_id BIGINT UNSIGNED NOT NULL,
  package_id BIGINT UNSIGNED NOT NULL,
  start_date DATE NULL,
  end_date DATE NULL,
  amount DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  payment_status VARCHAR(50) NULL,
  payment_method VARCHAR(100) NULL,
  transaction_id VARCHAR(150) NULL,
  invoice_id VARCHAR(150) NULL,
  status TINYINT NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_subscriptions_tenant_id (tenant_id),
  KEY idx_subscriptions_package_id (package_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS roles (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  tenant_id BIGINT UNSIGNED NULL,
  role_name VARCHAR(150) NOT NULL,
  remarks TEXT NULL,
  status TINYINT NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_roles_tenant_id (tenant_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS users (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  tenant_id BIGINT UNSIGNED NULL,
  role_id BIGINT UNSIGNED NULL,
  name VARCHAR(150) NOT NULL,
  email VARCHAR(190) NOT NULL,
  phone VARCHAR(50) NULL,
  password VARCHAR(255) NOT NULL,
  is_system_super_admin TINYINT NOT NULL DEFAULT 0,
  is_company_super_admin TINYINT NOT NULL DEFAULT 0,
  status TINYINT NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_users_email (email),
  KEY idx_users_tenant_id (tenant_id),
  KEY idx_users_role_id (role_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS menu_modules (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  menu_name VARCHAR(150) NOT NULL,
  parent_id BIGINT UNSIGNED NULL DEFAULT 0,
  menu_pic VARCHAR(500) NULL,
  link VARCHAR(255) NULL,
  status TINYINT NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_menu_modules_parent_id (parent_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS package_modules (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  package_id BIGINT UNSIGNED NOT NULL,
  menu_id BIGINT UNSIGNED NOT NULL,
  parent_menu_id BIGINT UNSIGNED NULL,
  status TINYINT NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_package_modules_package_id (package_id),
  KEY idx_package_modules_menu_id (menu_id),
  KEY idx_package_modules_parent_menu_id (parent_menu_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS role_menu_access (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  tenant_id BIGINT UNSIGNED NOT NULL,
  role_id BIGINT UNSIGNED NOT NULL,
  menu_id BIGINT UNSIGNED NOT NULL,
  can_view TINYINT NOT NULL DEFAULT 0,
  can_create TINYINT NOT NULL DEFAULT 0,
  can_edit TINYINT NOT NULL DEFAULT 0,
  can_delete TINYINT NOT NULL DEFAULT 0,
  status TINYINT NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_role_menu_access_tenant_role (tenant_id, role_id),
  KEY idx_role_menu_access_menu_id (menu_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS permissions (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  module VARCHAR(150) NOT NULL,
  action VARCHAR(100) NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS role_permissions (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  role_id BIGINT UNSIGNED NOT NULL,
  permission_id BIGINT UNSIGNED NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_role_permissions_role_id (role_id),
  KEY idx_role_permissions_permission_id (permission_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS custom_fields (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  tenant_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NULL,
  field_name VARCHAR(150) NOT NULL,
  field_label VARCHAR(150) NOT NULL,
  field_type VARCHAR(50) NOT NULL DEFAULT 'text',
  field_options TEXT NULL,
  placeholder VARCHAR(255) NULL,
  default_value TEXT NULL,
  validation_type VARCHAR(100) NULL,
  min_length INT NULL,
  max_length INT NULL,
  field_order INT NOT NULL DEFAULT 0,
  is_required TINYINT NOT NULL DEFAULT 0,
  show_in_form TINYINT NOT NULL DEFAULT 1,
  show_in_list TINYINT NOT NULL DEFAULT 1,
  status TINYINT NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_custom_fields_tenant (tenant_id),
  KEY idx_custom_fields_name (tenant_id, field_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS custom_field_module_assignment (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  tenant_id BIGINT UNSIGNED NULL,
  user_id BIGINT UNSIGNED NULL,
  module_id BIGINT UNSIGNED NOT NULL,
  custome_field_id BIGINT UNSIGNED NOT NULL,
  status TINYINT NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_cfma_tenant_module (tenant_id, module_id),
  KEY idx_cfma_field (custome_field_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS custom_field_values (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  module_id BIGINT UNSIGNED NOT NULL,
  tenant_id BIGINT UNSIGNED NULL,
  record_id BIGINT UNSIGNED NOT NULL,
  field_id BIGINT UNSIGNED NOT NULL,
  field_value TEXT NULL,
  value TEXT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_cfv_lookup (module_id, tenant_id, record_id),
  KEY idx_cfv_field_id (field_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS document_number_settings (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  document_type VARCHAR(100) NOT NULL,
  `type` VARCHAR(100) NOT NULL,
  prefix VARCHAR(50) NULL,
  current_number VARCHAR(100) NOT NULL,
  suffix VARCHAR(50) NULL,
  increment_by INT NOT NULL DEFAULT 1,
  tenant_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_document_number_settings (tenant_id, document_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS document_format_settings (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  tenant_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  module_id BIGINT UNSIGNED NOT NULL,
  document_type VARCHAR(100) NOT NULL,
  configuration JSON NOT NULL,
  is_active TINYINT NOT NULL DEFAULT 1,
  created_by BIGINT UNSIGNED NULL,
  updated_by BIGINT UNSIGNED NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_document_format_module (tenant_id, module_id),
  KEY idx_document_format_type (tenant_id, document_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS group_tbl (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  tenant_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  group_name VARCHAR(150) NOT NULL,
  group_description TEXT NULL,
  status TINYINT NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_group_tbl_tenant (tenant_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS customers (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  tenant_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  customer_type VARCHAR(100) NULL,
  primary_contact_f_name VARCHAR(150) NULL,
  primary_contact_l_name VARCHAR(150) NULL,
  company_name VARCHAR(200) NULL,
  display_name VARCHAR(200) NULL,
  email VARCHAR(190) NULL,
  work_phone VARCHAR(50) NULL,
  mobile_no VARCHAR(50) NULL,
  dob DATE NULL,
  doi DATE NULL,
  website VARCHAR(255) NULL,
  customer_group VARCHAR(150) NULL,
  gst_treatment VARCHAR(150) NULL,
  source_of_supply VARCHAR(150) NULL,
  pan VARCHAR(50) NULL,
  tax_preference VARCHAR(100) NULL,
  payment_terms VARCHAR(100) NULL,
  department VARCHAR(150) NULL,
  designation VARCHAR(150) NULL,
  document_1 VARCHAR(500) NULL,
  document_2 VARCHAR(500) NULL,
  document_1_name VARCHAR(255) NULL,
  document_2_name VARCHAR(255) NULL,
  exemption_reason TEXT NULL,
  opening_balance DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  billing_address TEXT NULL,
  billing_country VARCHAR(100) NULL,
  billing_city VARCHAR(100) NULL,
  billing_state VARCHAR(100) NULL,
  billing_pin VARCHAR(30) NULL,
  shipping_address TEXT NULL,
  shipping_country VARCHAR(100) NULL,
  shipping_city VARCHAR(100) NULL,
  shipping_state VARCHAR(100) NULL,
  shipping_pin VARCHAR(30) NULL,
  status TINYINT NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_customers_tenant (tenant_id),
  KEY idx_customers_display_name (tenant_id, display_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS vendor_master (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  tenant_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  primary_contact_f_name VARCHAR(150) NULL,
  primary_contact_l_name VARCHAR(150) NULL,
  company_name VARCHAR(200) NULL,
  display_name VARCHAR(200) NULL,
  email VARCHAR(190) NULL,
  work_phone VARCHAR(50) NULL,
  mobile_no VARCHAR(50) NULL,
  group_name VARCHAR(150) NULL,
  gst_treatment VARCHAR(150) NULL,
  source_of_supply VARCHAR(150) NULL,
  pan VARCHAR(50) NULL,
  opening_balance DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  payment_terms VARCHAR(100) NULL,
  tds VARCHAR(100) NULL,
  website VARCHAR(255) NULL,
  department VARCHAR(150) NULL,
  designation VARCHAR(150) NULL,
  document_1 VARCHAR(500) NULL,
  document_2 VARCHAR(500) NULL,
  document_1_name VARCHAR(255) NULL,
  document_2_name VARCHAR(255) NULL,
  billing_address TEXT NULL,
  billing_country VARCHAR(100) NULL,
  billing_city VARCHAR(100) NULL,
  billing_state VARCHAR(100) NULL,
  billing_pin VARCHAR(30) NULL,
  shipping_address TEXT NULL,
  shipping_country VARCHAR(100) NULL,
  shipping_city VARCHAR(100) NULL,
  shipping_state VARCHAR(100) NULL,
  shipping_pin VARCHAR(30) NULL,
  msme_registration_type VARCHAR(150) NULL,
  msme_registration_number VARCHAR(150) NULL,
  status TINYINT NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_vendor_master_tenant (tenant_id),
  KEY idx_vendor_master_display_name (tenant_id, display_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS vendor_bank_accounts (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  vendor_master_id BIGINT UNSIGNED NOT NULL,
  account_holder_name VARCHAR(200) NULL,
  bank_name VARCHAR(200) NULL,
  account_number VARCHAR(100) NULL,
  re_enter_account_number VARCHAR(100) NULL,
  ifsc VARCHAR(50) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_vendor_bank_accounts_vendor (vendor_master_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS bank_accounts (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  account_type VARCHAR(50) NOT NULL DEFAULT 'Bank',
  account_name VARCHAR(200) NOT NULL,
  account_number VARCHAR(100) NULL,
  bank_name VARCHAR(200) NULL,
  ifsc VARCHAR(50) NULL,
  opening_balance DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  description TEXT NULL,
  is_primary TINYINT NOT NULL DEFAULT 0,
  tenant_id BIGINT UNSIGNED NOT NULL,
  financial_year_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  maintain_user_id BIGINT UNSIGNED NULL,
  status TINYINT NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_bank_accounts_tenant_year (tenant_id, financial_year_id),
  KEY idx_bank_accounts_name (tenant_id, account_name),
  KEY idx_bank_accounts_number (tenant_id, account_number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS tax_rate (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  tax_rate_name VARCHAR(150) NOT NULL,
  tax_rate_percentage DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  tenant_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  status TINYINT NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_tax_rate_tenant (tenant_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS units (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  unit_name VARCHAR(150) NOT NULL,
  symbol VARCHAR(50) NOT NULL,
  tenant_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  status TINYINT NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_units_tenant (tenant_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS tds (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  tds_name VARCHAR(150) NOT NULL,
  tds_percentage DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  tenant_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  status TINYINT NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_tds_tenant (tenant_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS payment_terms (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  term_name VARCHAR(150) NOT NULL,
  no_of_days INT NOT NULL DEFAULT 0,
  tenant_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  status TINYINT NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_payment_terms_tenant (tenant_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS chartofaccounts_head_type (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  group_name VARCHAR(150) NOT NULL,
  parent_id BIGINT UNSIGNED NULL DEFAULT 0,
  status TINYINT NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_chart_head_parent (parent_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS chartofaccounts_name (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  account_name VARCHAR(150) NOT NULL,
  account_item VARCHAR(150) NULL,
  chartofaccounts_head_type_id BIGINT UNSIGNED NULL,
  tenant_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  status TINYINT NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_chart_name_tenant (tenant_id),
  KEY idx_chart_name_head_type (chartofaccounts_head_type_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS items (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `type` VARCHAR(100) NULL,
  unit VARCHAR(100) NULL,
  hsn_code VARCHAR(100) NULL,
  sac VARCHAR(100) NULL,
  tax_preference VARCHAR(100) NULL,
  tax_rate_id BIGINT UNSIGNED NULL,
  selling_price DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  chartofaccounts_name_id_sales BIGINT UNSIGNED NULL,
  sales_account_description TEXT NULL,
  cost_price DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  current_quantity DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  current_stock_value DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  chartofaccounts_name_id_purchase BIGINT UNSIGNED NULL,
  purchase_account_description TEXT NULL,
  vendor_master_id BIGINT UNSIGNED NULL,
  name VARCHAR(200) NOT NULL,
  enable_sales_information TINYINT NOT NULL DEFAULT 0,
  enable_purchase_information TINYINT NOT NULL DEFAULT 0,
  item_image VARCHAR(500) NULL,
  tenant_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  status TINYINT NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_items_tenant (tenant_id),
  KEY idx_items_tax_rate (tax_rate_id),
  KEY idx_items_sales_account (chartofaccounts_name_id_sales),
  KEY idx_items_purchase_account (chartofaccounts_name_id_purchase),
  KEY idx_items_vendor (vendor_master_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS stock_batches (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  item_id BIGINT UNSIGNED NOT NULL,
  source_type VARCHAR(100) NOT NULL,
  source_id BIGINT UNSIGNED NULL,
  quantity DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  remaining_quantity DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  unit_cost DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  total_cost DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  batch_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  tenant_id BIGINT UNSIGNED NOT NULL,
  status TINYINT NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_stock_batches_item (item_id),
  KEY idx_stock_batches_tenant (tenant_id),
  KEY idx_stock_batches_source (source_type, source_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS stock_movements (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  item_id BIGINT UNSIGNED NOT NULL,
  transaction_type VARCHAR(100) NOT NULL,
  transaction_id BIGINT UNSIGNED NULL,
  quantity DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  unit_cost DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  total_cost DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  movement_date DATE NULL,
  tenant_id BIGINT UNSIGNED NOT NULL,
  status TINYINT NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_stock_movements_item (item_id),
  KEY idx_stock_movements_tenant (tenant_id),
  KEY idx_stock_movements_transaction (transaction_type, transaction_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS invoice_master (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  customer_id BIGINT UNSIGNED NOT NULL,
  invoice_no VARCHAR(100) NOT NULL,
  order_no VARCHAR(100) NULL,
  invoice_date DATE NULL,
  term VARCHAR(100) NULL,
  due_date DATE NULL,
  salesperson VARCHAR(150) NULL,
  subject VARCHAR(255) NULL,
  customer_notes TEXT NULL,
  terms_and_conditions TEXT NULL,
  sub_total DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  tax_amount DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  cgst_amount DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  sgst_amount DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  igst_amount DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  tax_mode VARCHAR(50) NULL,
  customer_state VARCHAR(100) NULL,
  total DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  adjustment_value DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  invoice_attachment VARCHAR(500) NULL,
  status TINYINT NOT NULL DEFAULT 1,
  tenant_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_invoice_master_tenant (tenant_id),
  KEY idx_invoice_master_customer (customer_id),
  KEY idx_invoice_master_no (tenant_id, invoice_no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS invoice_items (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  invoice_master_id BIGINT UNSIGNED NOT NULL,
  item_id BIGINT UNSIGNED NULL,
  item_name VARCHAR(255) NULL,
  item_description TEXT NULL,
  item_type VARCHAR(100) NULL,
  hsn_sac VARCHAR(100) NULL,
  quantity DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  rate DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  tax VARCHAR(100) NULL,
  unit VARCHAR(50) NULL,
  amount DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  tenant_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_invoice_items_master (invoice_master_id),
  KEY idx_invoice_items_tenant (tenant_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS quotation_master (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  customer_id BIGINT UNSIGNED NOT NULL,
  quotation_no VARCHAR(100) NOT NULL,
  ref_no VARCHAR(100) NULL,
  quotation_date DATE NULL,
  term VARCHAR(100) NULL,
  expiry_date DATE NULL,
  salesperson VARCHAR(150) NULL,
  project_name VARCHAR(255) NULL,
  subject VARCHAR(255) NULL,
  customer_notes TEXT NULL,
  terms_and_conditions TEXT NULL,
  sub_total DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  tax_amount DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  cgst_amount DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  sgst_amount DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  igst_amount DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  tax_mode VARCHAR(50) NULL,
  customer_state VARCHAR(100) NULL,
  total DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  adjustment_value DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  quotation_attachment VARCHAR(500) NULL,
  status TINYINT NOT NULL DEFAULT 1,
  tenant_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_quotation_master_tenant (tenant_id),
  KEY idx_quotation_master_customer (customer_id),
  KEY idx_quotation_master_no (tenant_id, quotation_no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS quotation_items (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  quotation_master_id BIGINT UNSIGNED NOT NULL,
  item_id BIGINT UNSIGNED NULL,
  item_name VARCHAR(255) NULL,
  item_description TEXT NULL,
  item_type VARCHAR(100) NULL,
  hsn_sac VARCHAR(100) NULL,
  quantity DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  rate DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  tax VARCHAR(100) NULL,
  unit VARCHAR(50) NULL,
  amount DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  tenant_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_quotation_items_master (quotation_master_id),
  KEY idx_quotation_items_tenant (tenant_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS sales_order_master (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  customer_id BIGINT UNSIGNED NOT NULL,
  sales_order_no VARCHAR(100) NOT NULL,
  ref_no VARCHAR(100) NULL,
  sales_order_date DATE NULL,
  expected_shipment_date DATE NULL,
  payment_terms VARCHAR(100) NULL,
  delivery_method VARCHAR(150) NULL,
  salesperson VARCHAR(150) NULL,
  project_name VARCHAR(255) NULL,
  subject VARCHAR(255) NULL,
  customer_notes TEXT NULL,
  terms_and_conditions TEXT NULL,
  sub_total DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  tax_amount DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  cgst_amount DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  sgst_amount DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  igst_amount DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  tax_mode VARCHAR(50) NULL,
  customer_state VARCHAR(100) NULL,
  adjustment_value DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  total DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  sales_order_attachment VARCHAR(500) NULL,
  status TINYINT NOT NULL DEFAULT 1,
  tenant_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_sales_order_master_tenant (tenant_id),
  KEY idx_sales_order_master_customer (customer_id),
  KEY idx_sales_order_master_no (tenant_id, sales_order_no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS sales_order_items (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  sales_order_master_id BIGINT UNSIGNED NOT NULL,
  item_id BIGINT UNSIGNED NULL,
  item_name VARCHAR(255) NULL,
  item_description TEXT NULL,
  item_type VARCHAR(100) NULL,
  hsn_sac VARCHAR(100) NULL,
  quantity DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  rate DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  tax VARCHAR(100) NULL,
  unit VARCHAR(50) NULL,
  amount DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  tenant_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_sales_order_items_master (sales_order_master_id),
  KEY idx_sales_order_items_tenant (tenant_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS purchase_invoice_master (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  vendor_id BIGINT UNSIGNED NOT NULL,
  invoice_no VARCHAR(100) NOT NULL,
  invoice_date DATE NOT NULL,
  due_date DATE NULL,
  payment_term VARCHAR(100) NULL,
  term VARCHAR(100) NULL,
  order_no VARCHAR(100) NULL,
  reverse_charge TINYINT NOT NULL DEFAULT 0,
  is_reverse_charge TINYINT NOT NULL DEFAULT 0,
  subject VARCHAR(255) NULL,
  vendor_notes TEXT NULL,
  terms_and_conditions TEXT NULL,
  additional_tax VARCHAR(100) NULL,
  additional_tax_rate DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  sub_total DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  tax_amount DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  cgst_amount DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  sgst_amount DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  igst_amount DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  tax_mode VARCHAR(50) NULL,
  vendor_state VARCHAR(100) NULL,
  adjustment_label VARCHAR(100) NULL,
  adjustment_value DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  total DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  status TINYINT NOT NULL DEFAULT 1,
  tenant_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_purchase_invoice_master_tenant (tenant_id),
  KEY idx_purchase_invoice_master_vendor (vendor_id),
  UNIQUE KEY uq_purchase_invoice_no (tenant_id, invoice_no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS purchase_invoice_items (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  purchase_invoice_master_id BIGINT UNSIGNED NOT NULL,
  item_id BIGINT UNSIGNED NOT NULL,
  item_name VARCHAR(255) NULL,
  item_description TEXT NULL,
  item_type VARCHAR(100) NULL,
  hsn_sac VARCHAR(100) NULL,
  quantity DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  rate DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  tax VARCHAR(100) NULL,
  unit VARCHAR(50) NULL,
  amount DECIMAL(15,2) NOT NULL DEFAULT 0.00,
  tenant_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_purchase_invoice_items_master (purchase_invoice_master_id),
  KEY idx_purchase_invoice_items_item (item_id),
  KEY idx_purchase_invoice_items_tenant (tenant_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

SET FOREIGN_KEY_CHECKS = 1;
