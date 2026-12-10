-- | The specs that need no server or JavaScript library, run on their own: the same program on
-- | JavaScript (`bun`) and on Go (`googoo go --entry Test.CoreMain.main`).
module Test.CoreMain where

import Prelude

import Effect (Effect)
import Effect.Aff (launchAff_)
import Test.Core as Core
import Test.Spec.Reporter.Console (consoleReporter)
import Test.Spec.Runner (runSpec)

main :: Effect Unit
main = launchAff_ (runSpec [ consoleReporter ] Core.spec)
