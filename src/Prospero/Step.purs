module Prospero.Step where

import Data.Map (Map)
import Prospero.InputValue (InputValue)
import Prospero.ResponseValue (ResponseValue)
import Yoga.Om (Om)

data Step :: Type -> Row Type -> Type
data Step ctx errs
  = PureStep ResponseValue
  | ObjectStep String (Map String (Step ctx errs))
  | ListStep (Array (Step ctx errs))
  | FunctionStep (Map String InputValue -> Step ctx errs)
  | OmStep (Om ctx errs (Step ctx errs))
