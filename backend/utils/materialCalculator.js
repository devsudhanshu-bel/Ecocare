/**
 * Estimations for material composition of various e-waste categories
 * Values are in percentages (%)
 */
const COMPOSITION_MAP = {
  Smartphone: {
    metals: 0.3,
    semiconductors: 0.15,
    battery: 0.2,
    structure: 0.35,
  },
  Laptop: {
    metals: 0.25,
    semiconductors: 0.1,
    battery: 0.15,
    structure: 0.5,
  },
  Tablet: {
    metals: 0.28,
    semiconductors: 0.12,
    battery: 0.2,
    structure: 0.4,
  },
  Unknown: {
    metals: 0.1,
    semiconductors: 0.05,
    battery: 0.05,
    structure: 0.8,
  },
};

/**
 * Calculates estimated material yield in grams based on total device weight
 * @param {string} productType - Category of the device
 * @param {number} totalWeightGrams - weight in grams
 * @returns {object} - Estimated grams of each material category
 */
const calculateYield = (productType, totalWeightGrams) => {
  const composition = COMPOSITION_MAP[productType] || COMPOSITION_MAP.Unknown;

  return {
    metals: totalWeightGrams * composition.metals,
    semiconductors: totalWeightGrams * composition.semiconductors,
    battery: totalWeightGrams * composition.battery,
    structure: totalWeightGrams * composition.structure,
  };
};

module.exports = { calculateYield };
