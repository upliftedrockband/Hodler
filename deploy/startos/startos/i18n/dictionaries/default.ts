export const DEFAULT_LANG = 'en_US'

const dict = {
  // main.ts
  'Starting Hodler!': 0,
  Database: 1,
  'Waiting for PostgreSQL to be ready': 2,
  'PostgreSQL is ready': 3,
  'Web Interface': 4,
  'Hodler is ready': 5,
  'Hodler is not ready': 6,

  // interfaces.ts
  'Web UI': 7,
  'The Hodler web app and API. Point the Hodler Android app at this address.': 8,

  // actions/configure.ts
  'Esplora API': 9,
  'Esplora-compatible REST API used to read watch-only wallet history. Use your own Esplora server to keep wallet lookups private. The mempool package is not compatible yet.': 10,
  'Must be an http:// or https:// URL': 11,
  'News and fear and greed index': 12,
  'Show bitcoin news headlines and the fear and greed index. Turn off so Hodler only contacts your Esplora API and the price sources.': 13,
  Configure: 14,
  'Choose the Esplora API and the optional market feeds': 15,
} as const

/**
 * Plumbing. DO NOT EDIT.
 */
export type I18nKey = keyof typeof dict
export type LangDict = Record<(typeof dict)[I18nKey], string>
export default dict
