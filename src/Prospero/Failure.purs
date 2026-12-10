module Prospero.Failure
  ( class ArgumentFailure
  , argumentFailure
  , class FailureMessage
  , failureMessage
  , payloadText
  ) where

import Prelude

import Control.Monad.Except (runExcept)
import Data.Either (Either(..))
import Data.Number.Format as Number
import Data.Variant (Variant, inj, on)
import Data.Variant.Internal (VariantRep(..))
import Effect.Exception (Error, error, message)
import Foreign (Foreign, readBoolean, readNumber, readString)
import Prim.Row as Row
import Type.Proxy (Proxy(..))
import Unsafe.Coerce (unsafeCoerce)

-- | The error a resolver monad fails with when a field's arguments don't decode: the
-- | `wrongArgumentType` case of a variant of errors, as in `Om`, or a plain `Error`, as in `IO`.
class ArgumentFailure failure where
  argumentFailure :: String -> failure

instance ArgumentFailure Error where
  argumentFailure = error

instance Row.Cons "wrongArgumentType" String others errors => ArgumentFailure (Variant errors) where
  argumentFailure message = unsafeCoerce (inj (Proxy :: _ "wrongArgumentType") message :: Variant (wrongArgumentType :: String))

-- | The message a GraphQL error response carries for a failure the resolvers raised.
class FailureMessage failure where
  failureMessage :: failure -> String

instance FailureMessage Error where
  failureMessage = message

instance Row.Cons "exception" Error others errors => FailureMessage (Variant errors) where
  failureMessage failure = on (Proxy :: _ "exception") message payloadText (unsafeCoerce failure :: Variant (exception :: Error | others))

-- | JavaScript's `String(error.value)` for the payloads errors carry: a string as it is, a number or
-- | boolean as JavaScript writes it, and anything else as an object.
payloadText :: forall r. Variant r -> String
payloadText variant = case unsafeCoerce variant :: VariantRep Foreign of
  VariantRep { value } -> case runExcept (readString value), runExcept (readNumber value), runExcept (readBoolean value) of
    Right text, _, _ -> text
    _, Right number, _ -> Number.toString number
    _, _, Right boolean -> show boolean
    _, _, _ -> "[object Object]"
