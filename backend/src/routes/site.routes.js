const express = require('express');
const { z } = require('zod');
const validate = require('../middleware/validate');
const siteController = require('../controllers/site.controller');
const { dateString, idParamSchema } = require('../utils/schemas');

const router = express.Router();

const listQuerySchema = z.object({
  status: z.enum(['ONGOING', 'COMPLETED']).optional(),
  search: z.string().optional(),
});

const createSiteBody = z.object({
  clientName: z.string().trim().min(1, 'Client name is required').max(120),
  clientPhone: z.string().trim().min(6, 'Client phone is required').max(20),
  address: z.string().trim().min(1, 'Site address is required').max(300),
  contractAmountPaise: z.number().int().nonnegative('Contract amount must be 0 or more'),
  startDate: dateString,
  endDate: dateString.nullable().optional(),
  status: z.enum(['ONGOING', 'COMPLETED']).optional(),
});

const updateSiteBody = createSiteBody.partial();

router.get('/', validate({ query: listQuerySchema }), siteController.listSites);
router.post('/', validate({ body: createSiteBody }), siteController.createSite);
router.get('/:id', validate({ params: idParamSchema }), siteController.getSite);
router.get('/:id/summary', validate({ params: idParamSchema }), siteController.getSiteSummary);
router.put('/:id', validate({ params: idParamSchema, body: updateSiteBody }), siteController.updateSite);
router.patch('/:id', validate({ params: idParamSchema, body: updateSiteBody }), siteController.updateSite);
router.delete('/:id', validate({ params: idParamSchema }), siteController.deleteSite);

module.exports = router;
