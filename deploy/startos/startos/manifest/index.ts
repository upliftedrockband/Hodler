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
          'ghcr.io/upliftedrockband/hodler:1.2.1@sha256:cf3f82d6c7560fe1103056daf175748fac428da9f02c85b7aec8d3c6cb5c31bd',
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
