const fs = require('node:fs/promises');
const yaml = require('js-yaml');
const Ajv = require('ajv');
const addFormats = require('ajv-formats');
const ValidationError = require('../errors/ValidationError');
const { getRulesForType } = require('./rule-registry');

/**
 * ValidatorEngine encapsulates AJV logic and provides schema caching.
 * It follows Dependency Injection by accepting the schema object.
 */
class ValidatorEngine {
  constructor() {
    this.ajv = new Ajv({ allErrors: true, strict: false });
    addFormats(this.ajv);
    this.compiledValidators = new Map();
    this.schemaLoaded = false;
  }

  /**
   * Initializes the engine with a given schema object.
   * @param {Object} schemaDoc - Parsed YAML schema object
   */
  initSchema(schemaDoc) {
    this.ajv.removeSchema('addk-schema.yaml');
    this.ajv.addSchema(schemaDoc, 'addk-schema.yaml');
    this.compiledValidators.clear(); // Clear cache on new schema
    this.schemaLoaded = true;
  }

  /**
   * Gets or compiles a schema validator function from cache.
   * @param {string} type - Artifact type
   * @returns {Function} Compiled validator function
   */
  getValidator(type) {
    if (!this.schemaLoaded) {
      throw new Error('Schema not initialized. Call initSchema() first.');
    }

    if (!this.compiledValidators.has(type)) {
      const targetSchema = {
        $ref: `addk-schema.yaml#/definitions/${type.toLowerCase()}`,
      };
      const validate = this.ajv.compile(targetSchema);
      this.compiledValidators.set(type, validate);
    }

    return this.compiledValidators.get(type);
  }

  /**
   * Runs custom logic validations registered in the rule registry.
   * @param {Object} data - Parsed JSON
   * @param {string} type - Artifact type
   * @returns {Array<string>} List of custom errors
   */
  validateCustomRules(data, type) {
    let errors = [];
    const rules = getRulesForType(type);

    for (const rule of rules) {
      errors = errors.concat(rule.validate(data));
    }

    return errors;
  }

  /**
   * Validates a JSON string against the schema and custom rules.
   * @param {string} jsonData - The JSON string to validate
   * @param {string} expectedType - Artifact type (e.g., DIRECTIVE_ARTIFACT)
   * @returns {void} Throws ValidationError if invalid.
   */
  validateContent(jsonData, expectedType) {
    let data;
    try {
      data = JSON.parse(jsonData);
    } catch (e) {
      throw new Error(`Failed to parse JSON: ${e.message}`);
    }

    const validateFn = this.getValidator(expectedType);
    const valid = validateFn(data);
    const customErrors = this.validateCustomRules(data, expectedType);

    if (!valid || customErrors.length > 0) {
      const schemaErrors = validateFn.errors
        ? validateFn.errors.map((err) => `${err.instancePath} ${err.message}`)
        : [];
      throw new ValidationError(
        `Validation failed for ${expectedType}`,
        schemaErrors,
        customErrors
      );
    }
  }
}

/**
 * Utility function to load schema from a file.
 * @param {string} schemaPath - Absolute path to the schema YAML file
 * @returns {Promise<Object>} Parsed schema object
 */
async function loadSchemaFromFile(schemaPath) {
  try {
    const fileContents = await fs.readFile(schemaPath, 'utf8');
    return yaml.load(fileContents);
  } catch (e) {
    throw new Error(`Failed to load schema from ${schemaPath}: ${e.message}`);
  }
}

module.exports = {
  ValidatorEngine,
  loadSchemaFromFile,
};
