const asyncHandler = require('../utils/asyncHandler');
const siteService = require('../services/site.service');

const listSites = asyncHandler(async (req, res) => {
  const sites = await siteService.listSites(req.query);
  res.json({ sites });
});

const getSite = asyncHandler(async (req, res) => {
  const site = await siteService.getSiteById(req.params.id);
  res.json({ site });
});

const createSite = asyncHandler(async (req, res) => {
  const site = await siteService.createSite(req.body);
  res.status(201).json({ site });
});

const updateSite = asyncHandler(async (req, res) => {
  const site = await siteService.updateSite(req.params.id, req.body);
  res.json({ site });
});

const deleteSite = asyncHandler(async (req, res) => {
  const result = await siteService.deleteSite(req.params.id);
  res.json(result);
});

const getSiteSummary = asyncHandler(async (req, res) => {
  const summary = await siteService.getSiteSummary(req.params.id);
  res.json(summary);
});

module.exports = {
  listSites,
  getSite,
  createSite,
  updateSite,
  deleteSite,
  getSiteSummary,
};
