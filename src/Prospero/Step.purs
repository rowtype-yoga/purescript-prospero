module Prospero.Step where

import Data.Map (Map)
import Prospero.InputValue (InputValue)
import Prospero.ResponseValue (ResponseValue)

data Step :: (Type -> Type) -> Type
data Step m
  = PureStep ResponseValue
  | ObjectStep String (Map String (Step m))
  | ListStep (Array (Step m))
  | FunctionStep (Map String InputValue -> Step m)
  | EffectStep (m (Step m))
