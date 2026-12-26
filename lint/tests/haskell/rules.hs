module Demo where

import System.IO.Unsafe (unsafePerformIO)

isEmptyBad :: [a] -> Bool
-- ruleid: length-equals-zero
isEmptyBad xs = length xs == 0

isEmptyGood :: [a] -> Bool
-- ok: length-equals-zero
isEmptyGood xs = null xs

simplifyBad :: Bool -> Bool
-- ruleid: redundant-boolean-if
simplifyBad c = if c then True else False

simplifyGood :: Bool -> Int
-- ok: redundant-boolean-if
simplifyGood c = if c then 1 else 0

unsafeValue :: Int
-- ruleid: unsafe-perform-io
unsafeValue = unsafePerformIO (pure 42)

firstBad :: [a] -> a
-- ruleid: partial-head
firstBad xs = head xs

firstGood :: [a] -> Maybe a
-- ok: partial-head
firstGood [] = Nothing
firstGood (x:_) = Just x

sameCheck :: Eq a => a -> a -> Bool
sameCheck a b =
  -- ruleid: self-equality
  (a == a)
    -- ok: self-equality
    && (a == b)
