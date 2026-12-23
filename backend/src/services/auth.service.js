const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const prisma = require('../config/prisma');
const env = require('../config/env');
const { AppError } = require('../middleware/errorHandler');

function serializeUser(user) {
  return {
    id: user.id,
    name: user.name,
    phone: user.phone,
    username: user.username,
  };
}

async function login(identifier, pin) {
  const trimmed = identifier.trim();
  const user = await prisma.user.findFirst({
    where: {
      OR: [{ phone: trimmed }, { username: trimmed }],
    },
  });

  if (!user) {
    throw new AppError(401, 'Invalid phone/username or PIN.', 'INVALID_CREDENTIALS');
  }

  const matches = await bcrypt.compare(pin, user.pinHash);
  if (!matches) {
    throw new AppError(401, 'Invalid phone/username or PIN.', 'INVALID_CREDENTIALS');
  }

  if (!env.jwtSecret) {
    throw new AppError(500, 'Server JWT secret is not configured.', 'CONFIG_ERROR');
  }

  const token = jwt.sign(
    {
      sub: user.id,
      name: user.name,
      phone: user.phone,
      username: user.username,
    },
    env.jwtSecret,
    { expiresIn: env.jwtExpiresIn }
  );

  return {
    token,
    user: serializeUser(user),
  };
}

async function getMe(userId) {
  const user = await prisma.user.findUnique({ where: { id: userId } });
  if (!user) {
    throw new AppError(404, 'User not found.', 'NOT_FOUND');
  }
  return serializeUser(user);
}

async function changePin(userId, currentPin, newPin) {
  const user = await prisma.user.findUnique({ where: { id: userId } });
  if (!user) {
    throw new AppError(404, 'User not found.', 'NOT_FOUND');
  }

  const matches = await bcrypt.compare(currentPin, user.pinHash);
  if (!matches) {
    throw new AppError(400, 'Current PIN is incorrect.', 'INVALID_PIN');
  }

  const pinHash = await bcrypt.hash(newPin, 10);
  await prisma.user.update({
    where: { id: userId },
    data: { pinHash },
  });

  return { message: 'PIN updated successfully.' };
}

module.exports = {
  login,
  getMe,
  changePin,
};
