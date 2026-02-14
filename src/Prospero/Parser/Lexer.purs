module Prospero.Parser.Lexer
  ( lex
  ) where

import Prelude

import Data.Array as Array
import Data.Either (Either(..))
import Data.Int as Int
import Data.Maybe (Maybe(..))
import Data.Number as Number
import Data.String.CodeUnits as SCU
import Prospero.Parser.Token (SourcePos, SourceToken, Token(..), Trivia(..))

type LexState =
  { input :: String
  , position :: Int
  , length :: Int
  , line :: Int
  , column :: Int
  }

type LexError =
  { position :: SourcePos
  , message :: String
  }

lex :: String -> Either LexError (Array SourceToken)
lex input = go [] initialState
  where
  initialState :: LexState
  initialState =
    { input
    , position: 0
    , length: SCU.length input
    , line: 1
    , column: 1
    }

  go :: Array SourceToken -> LexState -> Either LexError (Array SourceToken)
  go acc state = do
    let { trivia, state: state1 } = lexTrivia state
    if state1.position >= state1.length then
      Right (Array.snoc acc (mkToken trivia state1 state1 TokEOF))
    else do
      { token, state: state2 } <- lexToken state1
      let tok = mkToken trivia state1 state2 token
      go (Array.snoc acc tok) state2

mkToken :: Array Trivia -> LexState -> LexState -> Token -> SourceToken
mkToken trivia startState endState token =
  { range: { start: pos startState, end: pos endState }
  , leadingTrivia: trivia
  , value: token
  }

pos :: LexState -> SourcePos
pos state = { line: state.line, column: state.column }

lexTrivia :: LexState -> { trivia :: Array Trivia, state :: LexState }
lexTrivia = go []
  where
  go acc state
    | state.position >= state.length = { trivia: acc, state }
    | otherwise = case peekChar state of
        Just ' ' -> do
          let { str, state: s } = consumeWhile state isWhitespace
          go (Array.snoc acc (WhitespaceTrivia str)) s
        Just '\t' -> do
          let { str, state: s } = consumeWhile state isWhitespace
          go (Array.snoc acc (WhitespaceTrivia str)) s
        Just '\n' -> do
          let s = advanceNewline state
          go (Array.snoc acc (WhitespaceTrivia "\n")) s
        Just '\r' -> do
          let s1 = advanceNewline state
          let
            s2 = case peekChar s1 of
              Just '\n' -> advance s1
              _ -> s1
          go (Array.snoc acc (WhitespaceTrivia "\r\n")) s2
        Just ',' -> go (Array.snoc acc CommaTrivia) (advance state)
        Just '#' -> do
          let s1 = advance state
          let { str, state: s2 } = consumeWhile s1 (\c -> c /= '\n' && c /= '\r')
          go (Array.snoc acc (CommentTrivia ("#" <> str))) s2
        _ -> { trivia: acc, state }

lexToken :: LexState -> Either LexError { token :: Token, state :: LexState }
lexToken state = case peekChar state of
  Nothing -> Left { position: pos state, message: "Unexpected end of input" }
  Just c -> case c of
    '{' -> Right { token: TokLeftBrace, state: advance state }
    '}' -> Right { token: TokRightBrace, state: advance state }
    '(' -> Right { token: TokLeftParen, state: advance state }
    ')' -> Right { token: TokRightParen, state: advance state }
    '[' -> Right { token: TokLeftBracket, state: advance state }
    ']' -> Right { token: TokRightBracket, state: advance state }
    '!' -> Right { token: TokBang, state: advance state }
    '$' -> Right { token: TokDollar, state: advance state }
    '@' -> Right { token: TokAt, state: advance state }
    ':' -> Right { token: TokColon, state: advance state }
    '=' -> Right { token: TokEquals, state: advance state }
    '|' -> Right { token: TokPipe, state: advance state }
    '.' -> lexSpread state
    '"' -> lexStringToken state
    _
      | isDigit c || c == '-' -> lexNumber state
      | isNameStart c -> lexName state
      | otherwise -> Left { position: pos state, message: "Unexpected character '" <> SCU.singleton c <> "'" }

lexSpread :: LexState -> Either LexError { token :: Token, state :: LexState }
lexSpread state = do
  let s1 = advance state
  case peekChar s1 of
    Just '.' -> do
      let s2 = advance s1
      case peekChar s2 of
        Just '.' -> Right { token: TokSpread, state: advance s2 }
        _ -> Left { position: pos state, message: "Expected '...'" }
    _ -> Left { position: pos state, message: "Expected '...'" }

lexStringToken :: LexState -> Either LexError { token :: Token, state :: LexState }
lexStringToken state = do
  let s1 = advance state
  case peekChar s1 of
    Just '"' -> do
      let s2 = advance s1
      case peekChar s2 of
        Just '"' -> lexBlockString (advance s2)
        _ -> Right { token: TokString "", state: s2 }
    _ -> lexString s1

lexString :: LexState -> Either LexError { token :: Token, state :: LexState }
lexString = go []
  where
  go acc state = case peekChar state of
    Nothing -> Left { position: pos state, message: "Unterminated string" }
    Just '"' -> Right { token: TokString (SCU.fromCharArray acc), state: advance state }
    Just '\\' -> do
      let s1 = advance state
      case peekChar s1 of
        Nothing -> Left { position: pos s1, message: "Unterminated string escape" }
        Just ec -> do
          let
            ch = case ec of
              'n' -> '\n'
              't' -> '\t'
              'r' -> '\r'
              '\\' -> '\\'
              '"' -> '"'
              '/' -> '/'
              _ -> ec
          go (Array.snoc acc ch) (advance s1)
    Just ch -> go (Array.snoc acc ch) (advance state)

lexBlockString :: LexState -> Either LexError { token :: Token, state :: LexState }
lexBlockString = go []
  where
  go acc state = case peekChar state of
    Nothing -> Left { position: pos state, message: "Unterminated block string" }
    Just '"' -> do
      let s1 = advance state
      case peekChar s1 of
        Just '"' -> do
          let s2 = advance s1
          case peekChar s2 of
            Just '"' -> Right { token: TokBlockString (SCU.fromCharArray acc), state: advance s2 }
            _ -> go (Array.snoc (Array.snoc acc '"') '"') s2
        _ -> go (Array.snoc acc '"') s1
    Just '\n' -> go (Array.snoc acc '\n') (advanceNewline state)
    Just '\r' -> do
      let s1 = advanceNewline state
      let
        s2 = case peekChar s1 of
          Just '\n' -> advance s1
          _ -> s1
      go (Array.snoc acc '\n') s2
    Just ch -> go (Array.snoc acc ch) (advance state)

lexNumber :: LexState -> Either LexError { token :: Token, state :: LexState }
lexNumber state = do
  let hasNeg = peekChar state == Just '-'
  let s1 = if hasNeg then advance state else state
  let { str: digits, state: s2 } = consumeWhile s1 isDigit
  let intStr = (if hasNeg then "-" else "") <> digits
  case peekChar s2 of
    Just '.' -> do
      let s3 = advance s2
      let { str: fracDigits, state: s4 } = consumeWhile s3 isDigit
      let numStr = intStr <> "." <> fracDigits
      case peekChar s4 of
        Just 'e' -> lexExponent numStr s4
        Just 'E' -> lexExponent numStr s4
        _ -> case Number.fromString numStr of
          Just n -> Right { token: TokFloat n, state: s4 }
          Nothing -> Left { position: pos state, message: "Invalid number" }
    Just 'e' -> lexExponent intStr s2
    Just 'E' -> lexExponent intStr s2
    _ -> case Int.fromString intStr of
      Just n -> Right { token: TokInt n, state: s2 }
      Nothing -> Left { position: pos state, message: "Invalid integer" }

lexExponent :: String -> LexState -> Either LexError { token :: Token, state :: LexState }
lexExponent prefix state = do
  let s1 = advance state
  let hasSign = peekChar s1 == Just '+' || peekChar s1 == Just '-'
  let s2 = if hasSign then advance s1 else s1
  let { str: expDigits, state: s3 } = consumeWhile s2 isDigit
  let
    signStr = case peekChar s1 of
      Just '+' | hasSign -> "+"
      Just '-' | hasSign -> "-"
      _ -> ""
  let numStr = prefix <> "e" <> signStr <> expDigits
  case Number.fromString numStr of
    Just n -> Right { token: TokFloat n, state: s3 }
    Nothing -> Left { position: pos state, message: "Invalid number" }

lexName :: LexState -> Either LexError { token :: Token, state :: LexState }
lexName state = do
  let { str, state: s } = consumeWhile state isNameChar
  Right { token: TokName str, state: s }

peekChar :: LexState -> Maybe Char
peekChar state = SCU.charAt state.position state.input

advance :: LexState -> LexState
advance state = state { position = state.position + 1, column = state.column + 1 }

advanceNewline :: LexState -> LexState
advanceNewline state = state { position = state.position + 1, line = state.line + 1, column = 1 }

consumeWhile :: LexState -> (Char -> Boolean) -> { str :: String, state :: LexState }
consumeWhile state pred = go state
  where
  start = state.position
  go s = case peekChar s of
    Just c | pred c -> go (advance s)
    _ -> { str: SCU.slice start s.position state.input, state: s }

isWhitespace :: Char -> Boolean
isWhitespace c = c == ' ' || c == '\t'

isNameStart :: Char -> Boolean
isNameStart c = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_'

isNameChar :: Char -> Boolean
isNameChar c = isNameStart c || isDigit c

isDigit :: Char -> Boolean
isDigit c = c >= '0' && c <= '9'
