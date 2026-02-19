module Prospero.GqlQuery where

data Query :: Type -> Type -> Type
data Query args result

data Mutation :: Type -> Type -> Type
data Mutation args result

data Subscription :: Type -> Type
data Subscription result
