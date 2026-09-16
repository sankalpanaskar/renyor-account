const SettingsService = require('../services/settings.service');

const getRequestFinancialYearId = (req) =>
  req.body?.financial_year_id ||
  req.query?.financial_year_id ||
  req.headers?.['x-financial-year-id'];

exports.createDocumentNumberSettings = async (req, res) => {
  try {
    const tenant_id = req.user.tenant_id;
    const user_id = req.user.userId;

    const settings = await SettingsService.createDocumentNumberSettings(
      {
        ...req.body,
        financial_year_id: getRequestFinancialYearId(req)
      },
      tenant_id,
      user_id
    );

    return res.success(
      200,
      'Document settings created successfully',
      settings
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
    const tenant_id = req.user.tenant_id;
    const { document_type } = req.query;

    const settings = await SettingsService.fetchDocumentNumberSettings(
      tenant_id,
      document_type,
      getRequestFinancialYearId(req)
    );

    return res.success(
      200,
      'Document settings fetched successfully',
      settings
    );
  } catch (err) {
    return res.error(
      500,
      err.message || 'Failed to fetch document settings'
    );
  }
};

exports.createDocumentFormatSettings = async (req, res) => {
  try {
    const tenant_id = req.user.tenant_id;
    const user_id = req.user.userId;

    const settings = await SettingsService.createDocumentFormatSettings(
      req.body,
      tenant_id,
      user_id
    );

    return res.success(
      200,
      'Document format settings created successfully',
      settings
    );
  } catch (err) {
    return res.error(
      400,
      err.message
    );
  }
};

exports.fetchDocumentFormatSettings = async (req, res) => {
  try {
    const tenant_id = req.user.tenant_id;
    const { id, module_id, document_type, is_active } = req.query;

    const settings = await SettingsService.fetchDocumentFormatSettings(
      tenant_id,
      { id, module_id, document_type, is_active }
    );

    return res.success(
      200,
      'Document format settings fetched successfully',
      settings
    );
  } catch (err) {
    return res.error(
      500,
      err.message || 'Failed to fetch document format settings'
    );
  }
};

exports.createGroup = async (req, res) => {
  try {
    const tenant_id = req.user.tenant_id;
    const user_id = req.user.userId;

    const group = await SettingsService.createGroup(req.body, tenant_id, user_id);

    return res.success(
      200,
      'Group created successfully',
      group
    );
  } catch (err) {
    return res.error(
      400,
      err.message
    );
  }
};

exports.fetchGroup = async (req, res) => {
  try {
    const tenant_id = req.user.tenant_id;
    const groups = await SettingsService.fetchGroup(tenant_id);

    return res.success(
      200,
      'Groups fetched successfully',
      groups
    );
  } catch (err) {
    return res.error(
      500,
      err.message || 'Failed to fetch groups'
    );
  }
};
