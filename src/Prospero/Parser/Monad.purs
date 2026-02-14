module Prospero.Parser.Monad
  ( Parser
  , ParseState
  , ParseError
  , runParser
  , take
  , expect
  , fail
  , try
  , lookAhead
  , many
  , many1
  , optional
  , eof
  ) where

import Prelude

import Control.Alt (class Alt, (<|>))
import Control.Lazy (class Lazy)
import Data.Array as Array
import Data.Either (Either(..))
import Data.Function.Uncurried (Fn2, Fn4, mkFn2, mkFn4, runFn2, runFn4)
import Data.Lazy as Lazy
import Data.List as List
import Data.Maybe (Maybe(..))
import Prospero.Parser.Token (SourcePos, SourceToken, Token(..))

type ParseState =
  { tokens :: Array SourceToken
  , position :: Int
  , length :: Int
  }

type ParseError =
  { position :: SourcePos
  , message :: String
  }

initialParseState :: Array SourceToken -> ParseState
initialParseState tokens =
  { tokens
  , position: 0
  , length: Array.length tokens
  }

newtype Parser a = Parser
  ( forall r
     . Fn4
         ParseState
         ((Unit -> r) -> r)
         (Fn2 ParseState ParseError r)
         (Fn2 ParseState a r)
         r
  )

instance Functor Parser where
  map f (Parser p) = Parser
    ( mkFn4 \state more resume done ->
        runFn4 p state more resume
          (mkFn2 \s a -> runFn2 done s (f a))
    )

instance Apply Parser where
  apply (Parser p1) (Parser p2) = Parser
    ( mkFn4 \state1 more resume done ->
        runFn4 p1 state1 more resume
          ( mkFn2 \state2 f ->
              more \_ ->
                runFn4 p2 state2 more resume
                  (mkFn2 \state3 a -> runFn2 done state3 (f a))
          )
    )

instance Applicative Parser where
  pure a = Parser (mkFn4 \state _ _ done -> runFn2 done state a)

instance Bind Parser where
  bind (Parser p1) k = Parser
    ( mkFn4 \state1 more resume done ->
        runFn4 p1 state1 more resume
          ( mkFn2 \state2 a ->
              more \_ -> do
                let (Parser p2) = k a
                runFn4 p2 state2 more resume done
          )
    )

instance Monad Parser

instance Alt Parser where
  alt (Parser k1) (Parser k2) = Parser
    ( mkFn4 \state1 more resume done -> do
        let startPos = state1.position
        runFn4 k1 state1 more
          ( mkFn2 \state2 error ->
              if state2.position > startPos then
                runFn2 resume state2 error
              else
                runFn4 k2 state1 more resume done
          )
          done
    )

instance Lazy (Parser a) where
  defer k = Parser
    ( mkFn4 \state more resume done -> do
        let (Parser p) = Lazy.force parser
        runFn4 p state more resume done
    )
    where
    parser = Lazy.defer k

take :: forall a. (SourceToken -> Either String a) -> Parser a
take k = Parser
  ( mkFn4 \state _ resume done ->
      case Array.index state.tokens state.position of
        Nothing ->
          runFn2 resume state { position: { line: 0, column: 0 }, message: "Unexpected end of input" }
        Just tok ->
          case k tok of
            Left msg ->
              runFn2 resume state { position: tok.range.start, message: msg }
            Right a ->
              runFn2 done (state { position = state.position + 1 }) a
  )

expect :: Token -> Parser SourceToken
expect expected = take \tok ->
  if tok.value == expected then Right tok
  else Left ("Expected " <> showToken expected <> ", got " <> showToken tok.value)

fail :: forall a. String -> Parser a
fail message = Parser
  ( mkFn4 \state _ resume _ -> do
      let
        position = case Array.index state.tokens state.position of
          Just tok -> tok.range.start
          Nothing -> { line: 0, column: 0 }
      runFn2 resume state { position, message }
  )

try :: forall a. Parser a -> Parser a
try (Parser p) = Parser
  ( mkFn4 \state1 more resume done ->
      runFn4 p state1 more
        (mkFn2 \_ error -> runFn2 resume state1 error)
        done
  )

lookAhead :: forall a. Parser a -> Parser a
lookAhead (Parser p) = Parser
  ( mkFn4 \state1 more resume done ->
      runFn4 p state1 more
        (mkFn2 \_ error -> runFn2 resume state1 error)
        (mkFn2 \_ value -> runFn2 done state1 value)
  )

many :: forall a. Parser a -> Parser (Array a)
many (Parser p) = Parser
  ( mkFn4 \state1 more _ done -> do
      let
        go = mkFn2 \acc state2 -> do
          let startPos = state2.position
          runFn4 p state2 more
            ( mkFn2 \state3 _ ->
                if state3.position > startPos then
                  runFn2 done state3 (Array.reverse (List.toUnfoldable acc))
                else
                  runFn2 done state2 (Array.reverse (List.toUnfoldable acc))
            )
            ( mkFn2 \state3 value ->
                more \_ -> runFn2 go (List.Cons value acc) state3
            )
      runFn2 go List.Nil state1
  )

many1 :: forall a. Parser a -> Parser (Array a)
many1 p = do
  first <- p
  rest <- many p
  pure (Array.cons first rest)

optional :: forall a. Parser a -> Parser (Maybe a)
optional p = (Just <$> p) <|> pure Nothing

eof :: Parser SourceToken
eof = take \tok -> case tok.value of
  TokEOF -> Right tok
  other -> Left ("Expected end of input, got " <> showToken other)

data Trampoline a = More (Unit -> Trampoline a) | Done a

runParser :: forall a. Array SourceToken -> Parser a -> Either ParseError a
runParser tokens (Parser p) =
  run $ runFn4 p (initialParseState tokens) More
    (mkFn2 \_ error -> Done (Left error))
    (mkFn2 \_ value -> Done (Right value))
  where
  run = case _ of
    More k -> run (k unit)
    Done a -> a

showToken :: Token -> String
showToken = case _ of
  TokName s -> "'" <> s <> "'"
  TokInt i -> show i
  TokFloat n -> show n
  TokString s -> "\"" <> s <> "\""
  TokBlockString _ -> "block string"
  TokBang -> "'!'"
  TokDollar -> "'$'"
  TokAt -> "'@'"
  TokColon -> "':'"
  TokEquals -> "'='"
  TokSpread -> "'...'"
  TokLeftParen -> "'('"
  TokRightParen -> "')'"
  TokLeftBrace -> "'{'"
  TokRightBrace -> "'}'"
  TokLeftBracket -> "'['"
  TokRightBracket -> "']'"
  TokPipe -> "'|'"
  TokEOF -> "end of input"
