const sales = require('../services/sales.service');
const SettingsService = require('../services/settings.service');

const getRequestFinancialYearId = (req) => {
  const financialYearId =
    req.body?.financial_year_id ||
    req.query?.financial_year_id ||
    req.headers?.['x-financial-year-id'];

  if (!financialYearId) {
    throw new Error('financial_year_id is required');
  }

  return financialYearId;
};

const buildCustomerUploadPath = (tenant_id, file) => {
  if (!file?.filename) {
    return null;
  }

  return `uploads/customers/${tenant_id}/${file.filename}`;
};

const buildVendorUploadPath = (tenant_id, file) => {
  if (!file?.filename) {
    return null;
  }

  return `uploads/vendors/${tenant_id}/${file.filename}`;
};

const buildItemUploadPath = (tenant_id, file) => {
  if (!file?.filename) {
    return null;
  }

  return `uploads/items/${tenant_id}/${file.filename}`;
};

const buildInvoiceUploadPath = (tenant_id, file) => {
  if (!file?.filename) {
    return null;
  }

  return `uploads/invoices/${tenant_id}/${file.filename}`;
};

const buildQuotationUploadPath = (tenant_id, file) => {
  if (!file?.filename) {
    return null;
  }

  return `uploads/quotations/${tenant_id}/${file.filename}`;
};

const buildSalesOrderUploadPath = (tenant_id, file) => {
  if (!file?.filename) {
    return null;
  }

  return `uploads/sales-orders/${tenant_id}/${file.filename}`;
};


exports.fetchCustomers = async (req, res) => {
  try {
    const { module_id } = req.query;   // <-- changed here

    if (!module_id) {
      return res.status(400).json({ message: "module_id is required" });
    }
    const tenant_id = req.user.tenant_id;
    const customers = await sales.fetchAllCustomers(tenant_id, module_id);

    return res.success(
      200,
      "Customers fetched successfully",
      customers
    );
  } catch (err) {
    return res.error(
      500,
      err.message || "Failed to fetch customers"
    );
  }
};

exports.fetchVendors = async (req, res) => {
  try {
    const { module_id } = req.query;   // <-- changed here

    if (!module_id) {
      return res.status(400).json({ message: "module_id is required" });
    }
    const tenant_id = req.user.tenant_id;
    const vendors = await sales.fetchVendors(tenant_id, module_id);

    return res.success(
      200,
      "Vendors fetched successfully",
      vendors
    );
  } catch (err) {
    return res.error(
      500,
      err.message || "Failed to fetch vendors"
    );
  }
};

    

exports.createCustomer1 = async (req, res) => {
  try {
    const tenant_id = req.user.tenant_id;
    
    console.log(req.body);
    const customers = await sales.createCustomer(req.body,tenant_id);

    return res.success(
      200,
      "Customer created successfully",
      customers
    );
  } catch (err) {
    return res.error(
      500,
      err.message
    );
  }
};

exports.createCustomer = async (req, res) => {
  try {
    const tenant_id = req.user.tenant_id;
    const user_id = req.user.userId;

    const uploaded_file_name_1 = buildCustomerUploadPath(
      tenant_id,
      req.files?.document_1?.[0]
    );
    const uploaded_file_name_2 = buildCustomerUploadPath(
      tenant_id,
      req.files?.document_2?.[0]
    );

    const customers = await sales.createCustomer(
      req.body,   // no parsing here
      tenant_id,
      user_id,
      uploaded_file_name_1,
      uploaded_file_name_2
    );
    return res.success(200, "Customer created successfully", customers);

    
  } catch (err) {
    return res.error(500, err.message);
  }
};

exports.editCustomer = async (req, res) => {
  try {
    const tenant_id = req.user.tenant_id;
    const user_id = req.user.userId;

    const uploaded_file_name_1 = buildCustomerUploadPath(
      tenant_id,
      req.files?.document_1?.[0]
    );
    const uploaded_file_name_2 = buildCustomerUploadPath(
      tenant_id,
      req.files?.document_2?.[0]
    );

    const customers = await sales.editCustomer(
      req.body,
      tenant_id,
      user_id,
      uploaded_file_name_1,
      uploaded_file_name_2
    );

    return res.success(200, "Customer updated successfully", customers);
  } catch (err) {
    return res.error(500, err.message);
  }
};

exports.createVendor = async (req, res) => {
  try {
    const tenant_id = req.user.tenant_id;
    const user_id = req.user.userId;

    const uploaded_file_name_1 = buildVendorUploadPath(
      tenant_id,
      req.files?.document_1?.[0]
    );
    const uploaded_file_name_2 = buildVendorUploadPath(
      tenant_id,
      req.files?.document_2?.[0]
    );

    const vendors = await sales.createVendor(
      req.body,   // no parsing here
      tenant_id,
      user_id,
      uploaded_file_name_1,
      uploaded_file_name_2
    );
    return res.success(200, "Vendor created successfully", vendors);
  } catch (err) {
    return res.error(500, err.message);
  }
};

exports.updateVendor = async (req, res) => {
  try {
    const tenant_id = req.user.tenant_id;
    const user_id = req.user.userId;

    const uploaded_file_name_1 = buildVendorUploadPath(
      tenant_id,
      req.files?.document_1?.[0]
    );
    const uploaded_file_name_2 = buildVendorUploadPath(
      tenant_id,
      req.files?.document_2?.[0]
    );

    const vendors = await sales.updateVendor(
      req.body,
      tenant_id,
      user_id,
      uploaded_file_name_1,
      uploaded_file_name_2
    );

    return res.success(200, "Vendor updated successfully", vendors);
  } catch (err) {
    return res.error(500, err.message);
  }
};



exports.createItem = async (req, res) => {
  try {
    const tenant_id = req.user.tenant_id;
    const user_id = req.user.userId;

    const item_image = buildItemUploadPath(
      tenant_id,
      req.files?.item_image?.[0]
    );

    const items = await sales.createItem(
      {
        ...req.body,
        financial_year_id: getRequestFinancialYearId(req)
      },   // no parsing here
      tenant_id,
      user_id,
      item_image
    );
    return res.success(200, "Item created successfully", items);
  } catch (err) {
    return res.error(500, err.message);
  }
};

exports.updateItem = async (req, res) => {
  try {
    const tenant_id = req.user.tenant_id;
    const user_id = req.user.userId;

    const item_image = buildItemUploadPath(
      tenant_id,
      req.files?.item_image?.[0]
    );

    const items = await sales.updateItem(
      {
        ...req.body,
        financial_year_id: getRequestFinancialYearId(req)
      },
      tenant_id,
      user_id,
      item_image
    );

    return res.success(200, "Item updated successfully", items);
  } catch (err) {
    return res.error(500, err.message);
  }
};

exports.fetchItems = async (req, res) => {
  try {
    const tenant_id = req.user.tenant_id;
    const { module_id, id } = req.query;

    const items = await sales.fetchItems(tenant_id, id, module_id);
    return res.success(200, "Items fetched successfully", items);
  } catch (err) {
    return res.error(500, err.message || "Failed to fetch items");
  }
};

exports.getchartofaccountsHeadType = async (req, res) => {
  try {
    
    const groups = await sales.getchartofaccountsHeadType();

    return res.success(
      200,
      "Group fetched successfully",
      groups
    );
  } catch (err) {
    return res.error(
      500,
      err.message || "Failed to fetch Group"
    );
  }
};
exports.getchartofaccountsItem = async (req, res) => {
  try {
    
    const groups = await sales.getchartofaccountsItem(req.user.tenant_id);

    return res.success(
      200,
      "Accounts Item fetched successfully",
      groups
    );
  } catch (err) {
    return res.error(
      500,
      err.message || "Failed to fetch Accounts Item"
    );
  }
};

exports.createTds = async (req, res) => {
  try {
    const tenant_id = req.user.tenant_id;
    const user_id = req.user.userId;
    
    console.log(req.body);
    const tds = await sales.createTds(req.body,tenant_id,user_id);

    return res.success(
      200,
      "TDS created successfully",
      tds 
    );
  } catch (err) {
     if(err.code==='ER_DUP_ENTRY'){
        return res.error(
              409,
              "this tds name already exists. Please use a different name."
            );
    }else{
      return res.error(
      400,
      err.message
       );
    }
  }
};

exports.insertUnit = async (req, res) => {
  try {
    const tenant_id = req.user.tenant_id;
    const user_id = req.user.userId;

    const unit = await sales.insertUnit(req.body, tenant_id, user_id);

    return res.success(
      200,
      "Unit created successfully",
      unit
    );
  } catch (err) {
    if (err.code === 'ER_DUP_ENTRY') {
      return res.error(
        409,
        "this unit already exists. Please use a different unit name."
      );
    }

    return res.error(
      400,
      err.message
    );
  }
};

exports.fetchUnits = async (req, res) => {
  try {
    const tenant_id = req.user.tenant_id;
    const units = await sales.fetchUnits(tenant_id);

    return res.success(
      200,
      "Units fetched successfully",
      units
    );
  } catch (err) {
    return res.error(
      500,
      err.message || "Failed to fetch units"
    );
  }
};

exports.fetchTds = async (req, res) => {
  try {
    
    const tds = await sales.fetchTds();

    return res.success(
      200,
      "TDS fetched successfully",
      tds
    );
  } catch (err) {
    return res.error(
      500,
      err.message || "Failed to fetch TDS"
    );
  }
};

exports.insertPaymentTerm = async (req, res) => {
  try {
    const tenant_id = req.user.tenant_id;
    const user_id = req.user.userId;
    
    const paymentTerms = await sales.insertPaymentTerm(req.body, tenant_id, user_id);

    return res.success(
      200,
      "Payment Term created successfully",
      paymentTerms 
    );
  } catch (err) {
     if(err.code==='ER_DUP_ENTRY'){
        return res.error(
              409,
              "this payment term already exists. Please use a different name."
            );
    }else{
      return res.error(
      400,
      err.message
      );
    }
  }
};



exports.fetchPaymentTerms = async (req, res) => {
  try {
    const tenant_id = req.user.tenant_id;
    const paymentTerms = await sales.fetchPaymentTerms(tenant_id);

    return res.success(
      200,
      "Payment Terms fetched successfully",
      paymentTerms
    );
  } catch (err) {
    return res.error(
      500,
      err.message || "Failed to fetch TDS"
    );
  }
};

exports.createchartofaccounts = async (req, res) => {
  try {
    const tenant_id = req.user.tenant_id;
    const user_id = req.user.userId;
    
    console.log(req.body);
    const chartOfAccountsName = await sales.createchartofaccounts(req.body,tenant_id,user_id);

    return res.success(
      200,
      "Chart of Accounts Name created successfully",
      chartOfAccountsName
    );
  } catch (err) {
     if(err.code==='ER_DUP_ENTRY'){
          return res.error(
                409,
                "this account name already exists under the same head type. Please use a different name."
              );
    }else{
      return res.error(
      400,
      err.message
       );
    }
  }
};

exports.createBankAccount = async (req, res) => {
  try {
    const bankAccount = await sales.createBankAccount(
      {
        ...req.body,
        financial_year_id: getRequestFinancialYearId(req)
      },
      req.user.tenant_id,
      req.user.userId
    );

    return res.success(
      200,
      'Bank account created successfully',
      bankAccount
    );
  } catch (err) {
    return res.error(400, err.message);
  }
};

exports.fetchBankCashAccounts = async (req, res) => {
  try {
    const bankAccounts = await sales.fetchBankCashAccounts(
      req.user.tenant_id,
      getRequestFinancialYearId(req)
    );

    return res.success(
      200,
      'Bank and cash accounts fetched successfully',
      bankAccounts
    );
  } catch (err) {
    return res.error(400, err.message);
  }
};

exports.createAccountsheadtype = async (req, res) => {
  try {
    
    
    console.log(req.body);
    const chartOfAccountsName = await sales.createAccountsheadtype(req.body);

    return res.success(
      200,
      "Chart of Accounts Name created successfully",
      chartOfAccountsName
    );
  } catch (err) {
     if(err.code==='ER_DUP_ENTRY'){
        return res.error(
              409,
              "this account name already exists under the same head type. Please use a different name."
            );
    }else{
      return res.error(
      400,
      err.message
       );
    }
  }
};
exports.createTaxRate = async (req, res) => {
  try {
    const tenant_id = req.user.tenant_id;
    const user_id = req.user.userId;
    
    console.log(req.body);
    const taxRate = await sales.createTaxRate(req.body,tenant_id,user_id);

    return res.success(
      200,
      "Tax Rate created successfully",
      taxRate
    );
  } catch (err) {
     if(err.code==='ER_DUP_ENTRY'){
        return res.error(
              409,
              "this tax rate already exists. Please use a different name."
            );
    }else{
      return res.error(
      400,
      err.message
       );
    }
  }
};

//invoice create
exports.createInvoice = async (req, res) => {
  try {
    const tenant_id = req.user.tenant_id;
    const user_id = req.user.userId;
    const invoice_attachment = buildInvoiceUploadPath(
      tenant_id,
      req.files?.invoice_attachment?.[0]
    );

    const invoice = await sales.createInvoice(
      {
        ...req.body,
        financial_year_id: getRequestFinancialYearId(req)
      },
      tenant_id,
      user_id,
      invoice_attachment
    );

    return res.success(
      200,
      "Invoice created successfully",
      invoice
    );
  } catch (err) {
    if(err.code==='ER_DUP_ENTRY'){
        return res.error(
              409,
              "Invoice No already Exist."
            );
    }else{
      return res.error(
      400,
      err.message
       );
    }
  }
};

//quotation create
exports.createQuotation = async (req, res) => {
  try {
    const tenant_id = req.user.tenant_id;
    const user_id = req.user.userId;
    const quotation_attachment = buildQuotationUploadPath(
      tenant_id,
      req.files?.quotation_attachment?.[0]
    );

    const quotation = await sales.createQuotation(
      {
        ...req.body,
        financial_year_id: getRequestFinancialYearId(req)
      },
      tenant_id,
      user_id,
      quotation_attachment
    );

    return res.success(
      200,
      "Quotation created successfully",
      quotation
    );
  } catch (err) {
    if(err.code==='ER_DUP_ENTRY'){
        return res.error(
              409,
              "Quotation No already Exist."
            );
    }else{
      return res.error(
      400,
      err.message
       );
    }
  }
};

//sales order create
exports.createSalesOrder = async (req, res) => {
  try {
    const tenant_id = req.user.tenant_id;
    const user_id = req.user.userId;
    const sales_order_attachment = buildSalesOrderUploadPath(
      tenant_id,
      req.files?.sales_order_attachment?.[0]
    );

    const salesOrder = await sales.createSalesOrder(
      {
        ...req.body,
        financial_year_id: getRequestFinancialYearId(req)
      },
      tenant_id,
      user_id,
      sales_order_attachment
    );

    return res.success(
      200,
      "Sales order created successfully",
      salesOrder
    );
  } catch (err) {
    if(err.code==='ER_DUP_ENTRY'){
        return res.error(
              409,
              "Sales Order No already Exist."
            );
    }else{
      return res.error(
      400,
      err.message
       );
    }
  }
};

//purchase invoice create
exports.createPurchaseInvoice = async (req, res) => {
  try {
    const tenant_id = req.user.tenant_id;
    const user_id = req.user.userId;

    const purchaseInvoice = await sales.createPurchaseInvoice(
      {
        ...req.body,
        financial_year_id: getRequestFinancialYearId(req)
      },
      tenant_id,
      user_id
    );

    return res.success(
      200,
      "Purchase invoice created successfully",
      purchaseInvoice
    );
  } catch (err) {
    if (err.code === 'ER_DUP_ENTRY') {
      return res.error(
        409,
        "Purchase Invoice No already Exist."
      );
    }

    return res.error(
      400,
      err.message
    );
  }
};

exports.updatePurchaseInvoice = async (req, res) => {
  try {
    const tenant_id = req.user.tenant_id;
    const user_id = req.user.userId;

    const purchaseInvoice = await sales.updatePurchaseInvoice(
      {
        ...req.body,
        financial_year_id: getRequestFinancialYearId(req)
      },
      tenant_id,
      user_id
    );

    return res.success(
      200,
      "Purchase invoice updated successfully",
      purchaseInvoice
    );
  } catch (err) {
    if (err.code === 'ER_DUP_ENTRY') {
      return res.error(
        409,
        "Purchase Invoice No already Exist."
      );
    }

    return res.error(
      400,
      err.message
    );
  }
};

exports.fetchInvoice = async (req, res) => {
  try {
    const tenant_id = req.user.tenant_id;
    const { id, module_id } = req.query;
    const financial_year_id = getRequestFinancialYearId(req);

    const invoices = await sales.fetchInvoice(tenant_id, id, module_id, financial_year_id);

    return res.success(
      200,
      id ? "Invoice fetched successfully" : "Invoices fetched successfully",
      invoices
    );
  } catch (err) {
    return res.error(
      500,
      err.message || "Failed to fetch invoice"
    );
  }
};

exports.fetchQuotation = async (req, res) => {
  try {
    const tenant_id = req.user.tenant_id;
    const { id, module_id } = req.query;
    const financial_year_id = getRequestFinancialYearId(req);

    const quotations = await sales.fetchQuotation(tenant_id, id, module_id, financial_year_id);

    return res.success(
      200,
      id ? "Quotation fetched successfully" : "Quotations fetched successfully",
      quotations
    );
  } catch (err) {
    return res.error(
      500,
      err.message || "Failed to fetch quotation"
    );
  }
};

exports.fetchSalesOrder = async (req, res) => {
  try {
    const tenant_id = req.user.tenant_id;
    const { id, module_id } = req.query;
    const financial_year_id = getRequestFinancialYearId(req);

    const salesOrders = await sales.fetchSalesOrder(tenant_id, id, module_id, financial_year_id);

    return res.success(
      200,
      id ? "Sales order fetched successfully" : "Sales orders fetched successfully",
      salesOrders
    );
  } catch (err) {
    return res.error(
      500,
      err.message || "Failed to fetch sales order"
    );
  }
};

exports.fetchPurchaseInvoice = async (req, res) => {
  try {
    const tenant_id = req.user.tenant_id;
    const { id, module_id } = req.query;
    const financial_year_id = getRequestFinancialYearId(req);

    const purchaseInvoices = await sales.fetchPurchaseInvoice(tenant_id, id, module_id, financial_year_id);

    return res.success(
      200,
      id ? "Purchase invoice fetched successfully" : "Purchase invoices fetched successfully",
      purchaseInvoices
    );
  } catch (err) {
    return res.error(
      500,
      err.message || "Failed to fetch purchase invoice"
    );
  }
};

exports.fetchTaxRate = async (req, res) => {
  try {
    const tenant_id = req.user.tenant_id;
    const taxRates = await sales.fetchTaxRate(tenant_id);

    return res.success(
      200,
      "Tax Rates fetched successfully",
      taxRates
    );
  } catch (err) {
    return res.error(
      500,
      err.message || "Failed to fetch Tax Rates"
    );
  }
};

exports.documentNumberSettings = async (req, res) => {
  try {
    const tenant_id = req.user.tenant_id;
    const user_id = req.user.userId;
    
    console.log(req.body);
    const taxRate = await SettingsService.createDocumentNumberSettings(
      {
        ...req.body,
        financial_year_id: getRequestFinancialYearId(req)
      },
      tenant_id,
      user_id
    );

    return res.success(
      200,
      "Document Configuration created successfully",
      taxRate
    );
  } catch (err) {
     
      return res.error(
      400,
      err.message
       );
    
  }
};


exports.fetchDocumentNumberSettings = async (req, res) => {
  try {
    const { document_type } = req.query;   // <-- changed here

    if (!document_type) {
      return res.status(400).json({ message: "document_type is required" });
    }
    const tenant_id = req.user.tenant_id;
    const documents = await SettingsService.fetchDocumentNumberSettings(
      tenant_id,
      document_type,
      getRequestFinancialYearId(req)
    );

    return res.success(
      200,
      "Documents fetched successfully",
      documents
    );
  } catch (err) {
    return res.error(
      500,
      err.message || "Failed to fetch documents"
    );
  }
};

exports.createDocumentPdf = async (req, res) => {
  try {
    const tenant_id = req.user.tenant_id;
    const user_id = req.user.userId;
    const { document_type, html, file_name } = req.body || {};

    if (!document_type) {
      return res.error(400, "document_type is required");
    }

    if (!html || typeof html !== 'string' || !html.trim()) {
      return res.error(400, "html is required");
    }

    const documentPdf = await sales.createDocumentPdf(
      tenant_id,
      user_id,
      document_type,
      html,
      file_name || null
    );
    const absoluteUrl = `${req.protocol}://${req.get('host')}${documentPdf.pdf_url}`;

    return res.success(
      200,
      "Document PDF created successfully",
      {
        ...documentPdf,
        pdf_link: absoluteUrl
      }
    );
  } catch (err) {
    return res.error(
      500,
      err.message || "Failed to create document PDF"
    );
  }
};
