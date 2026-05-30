class ValidationError extends Error {
  constructor(message, schemaErrors = [], customErrors = []) {
    super(message);
    this.name = 'ValidationError';
    this.schemaErrors = schemaErrors;
    this.customErrors = customErrors;
  }
}

module.exports = ValidationError;
