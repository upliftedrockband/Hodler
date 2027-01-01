import { setupManifest } from '@start9labs/start-sdk'
import { long, short } from './i18n'

export const manifest = setupManifest({
  id: 'hodler',
  title: 'Hodler',
  license: 'AGPL-3.0',
  packageRepo: 'https://github.com/Start9-Community/hodler-startos',
  upstreamRepo: 'https://github.com/upliftedrockband/Hodler',
  marketingUrl: 'https://github.com/upliftedrockband/Hodler',
  donationUrl: 'https://github.com/upliftedrockband/Hodler#support',
  description: { short, long },
  volumes: ['startos', 'db'],
  images: {
    main: {
      source: {
        dockerTag:
          'ghcr.io/upliftedrockband/hodler:1.2.6@sha256:3f3ae775be619acad8a3ddd930d356736e8309402d26b3670c903f0b339c375a',
      },
      arch: ['x86_64', 'aarch64'],
    },
    postgres: {
      source: {
        dockerTag:
          'postgres:16.16-alpine@sha256:e7642ac3e515e24afb33f63eb6a21f3326e4c0ae6110129f5ef206ee48502c93',
      },
      arch: ['x86_64', 'aarch64'],
    },
  },
})
