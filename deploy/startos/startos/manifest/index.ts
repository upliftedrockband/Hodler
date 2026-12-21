import { setupManifest } from '@start9labs/start-sdk'
import { long, short } from './i18n'

export const manifest = setupManifest({
  id: 'hodler',
  title: 'Hodler',
  license: 'AGPL-3.0',
  packageRepo: 'https://github.com/upliftedrockband/hodler-startos',
  upstreamRepo: 'https://github.com/upliftedrockband/Hodler',
  marketingUrl: 'https://github.com/upliftedrockband/Hodler',
  donationUrl: 'https://github.com/upliftedrockband/Hodler#support',
  description: { short, long },
  volumes: ['startos', 'db'],
  images: {
    main: {
      source: {
        dockerTag: 'ghcr.io/upliftedrockband/hodler:1.2.0',
      },
      arch: ['x86_64', 'aarch64'],
    },
    postgres: {
      source: {
        dockerTag: 'postgres:16-alpine',
      },
      arch: ['x86_64', 'aarch64'],
    },
  },
})
