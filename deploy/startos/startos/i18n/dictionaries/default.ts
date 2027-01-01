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
  'The Hodler web app, and the API the Android app connects to': 8,

  // actions/configure.ts
  'Esplora API': 9,
  'Esplora-compatible REST API used to read watch-only wallet history. Use your own Esplora server to keep wallet lookups private. The public default is mempool.space. The StartOS Mempool service does not provide the endpoints Hodler needs.': 10,
  'Must be an http:// or https:// URL': 11,
  Configure: 12,
  'Choose the server Hodler asks for wallet history': 13,

  // actions/resetPassword.ts
  'Reset Administrator Password': 14,
  'Give an administrator a new random password, for when it is forgotten': 15,
  'Replaces the current password and signs the account out within 15 minutes. Two-factor authentication stays on.': 16,
  Account: 17,
  'That account is not an administrator': 18,
  'Password Reset': 19,
  'Sign in with this password, then choose your own in Hodler. If Hodler rejects it after several failed attempts, restart the service or wait 15 minutes.': 20,
  Email: 21,
  Password: 22,
} as const

/**
 * Plumbing. DO NOT EDIT.
 */
export type I18nKey = keyof typeof dict
export type LangDict = Record<(typeof dict)[I18nKey], string>
export default dict
