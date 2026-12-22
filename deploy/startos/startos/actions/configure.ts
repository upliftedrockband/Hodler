import { storeJson } from '../fileModels/store.json'
import { i18n } from '../i18n'
import { sdk } from '../sdk'
import { defaultEsploraUrl } from '../utils'

const { InputSpec, Value } = sdk

export const inputSpec = InputSpec.of({
  esploraUrl: Value.text({
    name: i18n('Esplora API'),
    description: i18n(
      'Esplora-compatible REST API used to read watch-only wallet history. Use your own Esplora server to keep wallet lookups private. The public default is mempool.space. The StartOS Mempool service does not provide the endpoints Hodler needs.',
    ),
    required: true,
    default: defaultEsploraUrl,
    patterns: [
      {
        regex: '^https?://.+',
        description: i18n('Must be an http:// or https:// URL'),
      },
    ],
  }),
})

export const configure = sdk.Action.withInput(
  'configure',
  async () => ({
    name: i18n('Configure'),
    description: i18n('Choose the server Hodler asks for wallet history'),
    warning: null,
    allowedStatuses: 'any',
    group: null,
    visibility: 'enabled',
  }),
  inputSpec,
  async () => ({
    esploraUrl:
      (await storeJson.read((s) => s.esploraUrl).once()) ?? defaultEsploraUrl,
  }),
  async ({ effects, input }) => storeJson.merge(effects, input),
)
