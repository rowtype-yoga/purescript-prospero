module Prospero.Parser.Monad
  ( Parser(..)
  , ParseState
  , ParseError
  , runParser
  , satisfy
  , char
  , string
  , fail
  , try
  , lookAhead
  , many
  , many1
  , optional
  , eof
  , skipWhitespace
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
import Data.String.CodeUnits as SCU

type ParseState =
  { input :: String
  , position :: Int
  , length :: Int
  }

type ParseError =
  { position :: Int
  , message :: String
  }

initialParseState :: String -> ParseState
initialParseState input =
  { input
  , position: 0
  , length: SCU.length input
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
        let consumed = state1.position
        runFn4 k1 state1 more
          ( mkFn2 \state2 error ->
              if state2.position > consumed then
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

satisfy :: (Char -> Boolean) -> Parser Char
satisfy pred = Parser
  ( mkFn4 \state _ resume done ->
      case SCU.charAt state.position state.input of
        Just c | pred c ->
          runFn2 done (state { position = state.position + 1 }) c
        Just c ->
          runFn2 resume state
            { position: state.position
            , message: "Unexpected character '" <> SCU.singleton c <> "'"
            }
        Nothing ->
          runFn2 resume state
            { position: state.position
            , message: "Unexpected end of input"
            }
  )

char :: Char -> Parser Char
char c = satisfy (_ == c)

string :: String -> Parser String
string s = Parser
  ( mkFn4 \state _ resume done -> do
      let len = SCU.length s
      let slice = SCU.slice state.position (state.position + len) state.input
      if slice == s then
        runFn2 done (state { position = state.position + len }) s
      else
        runFn2 resume state
          { position: state.position
          , message: "Expected '" <> s <> "'"
          }
  )

fail :: forall a. String -> Parser a
fail message = Parser
  ( mkFn4 \state _ resume _ ->
      runFn2 resume state { position: state.position, message }
  )

try :: forall a. Parser a -> Parser a
try (Parser p) = Parser
  ( mkFn4 \state1 more resume done ->
      runFn4 p state1 more
        ( mkFn2 \_ error ->
            runFn2 resume state1 error
        )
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

eof :: Parser Unit
eof = Parser
  ( mkFn4 \state _ resume done ->
      if state.position >= state.length then
        runFn2 done state unit
      else
        runFn2 resume state
          { position: state.position
          , message: "Expected end of input"
          }
  )

skipWhitespace :: Parser Unit
skipWhitespace = Parser
  ( mkFn4 \state _ _ done -> do
      let pos = skipWS state.input state.position state.length
      runFn2 done (state { position = pos }) unit
  )
  where
  skipWS :: String -> Int -> Int -> Int
  skipWS input pos len
    | pos >= len = pos
    | otherwise = case SCU.charAt pos input of
        Just ' ' -> skipWS input (pos + 1) len
        Just '\t' -> skipWS input (pos + 1) len
        Just '\n' -> skipWS input (pos + 1) len
        Just '\r' -> skipWS input (pos + 1) len
        Just ',' -> skipWS input (pos + 1) len
        Just '#' -> skipComment input (pos + 1) len
        _ -> pos

  skipComment :: String -> Int -> Int -> Int
  skipComment input pos len
    | pos >= len = pos
    | otherwise = case SCU.charAt pos input of
        Just '\n' -> skipWS input (pos + 1) len
        Just '\r' -> skipWS input (pos + 1) len
        _ -> skipComment input (pos + 1) len

data Trampoline a = More (Unit -> Trampoline a) | Done a

runParser :: forall a. String -> Parser a -> Either ParseError a
runParser input (Parser p) =
  run $ runFn4 p (initialParseState input) More
    (mkFn2 \_ error -> Done (Left error))
    (mkFn2 \_ value -> Done (Right value))
  where
  run = case _ of
    More k -> run (k unit)
    Done a -> a
