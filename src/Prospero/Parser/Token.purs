module Prospero.Parser.Token where

import Prelude

import Data.Newtype (class Newtype)
import Data.Tuple.Nested (type (/\))

type SourcePos =
  { line :: Int
  , column :: Int
  }

type SourceRange =
  { start :: SourcePos
  , end :: SourcePos
  }

data Trivia
  = WhitespaceTrivia String
  | CommentTrivia String
  | CommaTrivia

type SourceToken =
  { range :: SourceRange
  , leadingTrivia :: Array Trivia
  , value :: Token
  }

data Token
  = TokName String
  | TokInt Int
  | TokFloat Number
  | TokString String
  | TokBlockString String
  | TokBang
  | TokDollar
  | TokAt
  | TokColon
  | TokEquals
  | TokSpread
  | TokLeftParen
  | TokRightParen
  | TokLeftBrace
  | TokRightBrace
  | TokLeftBracket
  | TokRightBracket
  | TokPipe
  | TokEOF

derive instance Eq Token

newtype Name = Name { token :: SourceToken, name :: String }

derive instance Newtype Name _

newtype Wrapped a = Wrapped
  { open :: SourceToken
  , value :: a
  , close :: SourceToken
  }

derive instance Newtype (Wrapped a) _

newtype Separated a = Separated
  { head :: a
  , tail :: Array (SourceToken /\ a)
  }

derive instance Newtype (Separated a) _
