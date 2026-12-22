import { storeJson } from '../fileModels/store.json'
import { i18n } from '../i18n'
import { sdk } from '../sdk'
import { defaultEsploraUrl } from '../utils'

const { InputSpec, Value } = sdk

export const inputSpec = InputSpec.of({
  esploraUrl: Value.text({
    name: i18n('Esplora API'),
    description: i18n(
      'Esplora-compatible REST API used to read watch-only wallet history. Use your own Esplora server to keep wallet lookups private. The mempool package is not compatible yet.',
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
  marketFeedsEnabled: Value.toggle({
    name: i18n('News and fear and greed index'),
    description: i18n(
      'Show bitcoin news headlines and the fear and greed index. Turn off so Hodler only contacts your Esplora API and the price sources.',
    ),
    default: true,
  }),
})

export const configure = sdk.Action.withInput(
  'configure',
  async () => ({
    name: i18n('Configure'),
    description: i18n('Choose the Esplora API and the optional market feeds'),
    warning: null,
    allowedStatuses: 'any',
    group: null,
    visibility: 'enabled',
  }),
  inputSpec,
  async ({ effects }) => {
    const store = await storeJson.read().once()
    return {
      esploraUrl: store?.esploraUrl ?? defaultEsploraUrl,
      marketFeedsEnabled: store?.marketFeedsEnabled ?? true,
    }
  },
  async ({ effects, input }) => storeJson.merge(effects, input),
)
