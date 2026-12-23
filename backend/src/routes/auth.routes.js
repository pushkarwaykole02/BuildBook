const express = require('express');
const { z } = require('zod');
const validate = require('../middleware/validate');
const requireAuth = require('../middleware/auth');
const authController = require('../controllers/auth.controller');
const { pinSchema } = require('../utils/schemas');

const router = express.Router();

const loginBodySchema = z
  .object({
    identifier: z.string().trim().min(1).optional(),
    phone: z.string().trim().min(1).optional(),
    username: z.string().trim().min(1).optional(),
    pin: pinSchema,
  })
  .refine((d) => Boolean(d.identifier || d.phone || d.username), {
    message: 'Phone number or username is required',
    path: ['identifier'],
  });

const changePinBodySchema = z.object({
  currentPin: pinSchema,
  newPin: pinSchema,
});

router.post('/login', validate({ body: loginBodySchema }), authController.login);
router.get('/me', requireAuth, authController.getMe);
router.post(
  '/change-pin',
  requireAuth,
  validate({ body: changePinBodySchema }),
  authController.changePin
);

module.exports = router;
