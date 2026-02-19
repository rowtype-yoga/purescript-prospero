module Prospero.GqlQuery where

data GqlQuery :: Type -> Type -> Type
data GqlQuery args result

data GqlMutation :: Type -> Type -> Type
data GqlMutation args result

data GqlSubscription :: Type -> Type
data GqlSubscription result
