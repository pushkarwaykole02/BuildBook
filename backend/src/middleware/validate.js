const { AppError } = require('./errorHandler');

function validate({ body, query, params }) {
  return (req, _res, next) => {
    try {
      if (params) {
        req.params = params.parse(req.params);
      }
      if (query) {
        req.query = query.parse(req.query);
      }
      if (body) {
        req.body = body.parse(req.body);
      }
      return next();
    } catch (err) {
      if (err && err.name === 'ZodError') {
        return next(err);
      }
      return next(new AppError(400, 'Invalid request parameters', 'VALIDATION_ERROR'));
    }
  };
}

module.exports = validate;
