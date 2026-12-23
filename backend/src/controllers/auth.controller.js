const asyncHandler = require('../utils/asyncHandler');
const authService = require('../services/auth.service');

const login = asyncHandler(async (req, res) => {
  const identifier = req.body.identifier || req.body.phone || req.body.username;
  const result = await authService.login(identifier, req.body.pin);
  res.json(result);
});

const getMe = asyncHandler(async (req, res) => {
  const user = await authService.getMe(req.user.id);
  res.json({ user });
});

const changePin = asyncHandler(async (req, res) => {
  const result = await authService.changePin(
    req.user.id,
    req.body.currentPin,
    req.body.newPin
  );
  res.json(result);
});

module.exports = {
  login,
  getMe,
  changePin,
};
