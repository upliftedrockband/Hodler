import { sdk } from '../sdk'
import { configure } from './configure'
import { resetPassword } from './resetPassword'

export const actions = sdk.Actions.of()
  .addAction(configure)
  .addAction(resetPassword)
