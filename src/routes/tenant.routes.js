const router = require('express').Router();
const TenantController = require('../controllers/tenant.controller');
const auth = require('../middleware/auth');
const authSuperadmin = require('../middleware/authSuperAdmin');
const authSuperAdminAndCompanySuperAdmin = require('../middleware/authSuperAdminAndCompanySuperAdmin');
const createUpload = require('../middleware/upload');
const upload = createUpload('../uploads/tenants/tmp');

router.post(
  '/create-tenant',
  authSuperadmin,
  upload.fields([{ name: 'logo', maxCount: 1 }]),
  TenantController.create
);
// router.post("/create-tenant", authSuperadmin, (req, res, next) => {
//   upload.single("logo")(req, res, function (err) {
//     if (err) {
//       if (err.code === "LIMIT_UNEXPECTED_FILE") {
//         return res.status(400).json({ message: `Unexpected file field: ${err.field}. Expected 'logo'.` });
//       }
//       return res.status(400).json({ message: err.message });
//     }
//     next();
//   });
// }, TenantController.create);
router.get('/fetch-tenant', authSuperadmin, TenantController.getAll);
router.get('/fetch-my-tenant', auth, TenantController.getCurrentTenant);
router.post(
  '/update-my-tenant',
  auth,
  upload.fields([{ name: 'logo', maxCount: 1 }]),
  TenantController.updateCurrentTenant
);
router.post(
  '/create-subscription',
  authSuperadmin,
  TenantController.createSubscription
);
router.get(
  '/fetch-subscriptions',
  auth,
  TenantController.getSubscriptionsByTenantId
);
router.get(
  '/fetch-financial-years',
  auth,
  TenantController.getFinancialYearsByTenantId
);
router.post(
  '/set-default-financial-year',
  authSuperAdminAndCompanySuperAdmin,
  TenantController.setDefaultFinancialYear
);
router.post(
  '/close-financial-year',
  authSuperAdminAndCompanySuperAdmin,
  TenantController.closeFinancialYear
);

module.exports = router;
