module Kt2_test8

import Data.Vect


sumhelper : Integer -> IO ()
sumhelper acc = do
  sisend <- getLine
  let num : Integer = cast sisend
  if num == 0 then
                 putStrLn (show acc)
    else
      sumhelper (acc + num)


sum_till_z : IO ()
sum_till_z = sumhelper 0

halfCeil : Nat -> Nat
halfCeil 0 = 0
halfCeil (S 0) = 1
halfCeil (S (S k)) = S (halfCeil k)

pairSum : Vect n Int -> Vect (halfCeil n) Int
pairSum [] = []
pairSum (x :: y :: xs) = (x + y) :: pairSum xs
pairSum [x] = [x]

replaceAt : (k : Nat) -> a -> Vect (k + 1 + n) a -> (a, Vect (k + 1 + n) a)
replaceAt 0 x (y :: xs) = (y, x :: xs)
replaceAt (S k) x (y :: xs) =
  let (old, xs') = replaceAt k x xs
  in (old, y :: xs')

namespace Lin
  public export
  data List : Type -> Type where
    Nil  : Lin.List a
    (::) : (1 _ : a) -> (1 _ : Lin.List a) -> Lin.List a

reverseL : (1 _ : Lin.List a) -> Lin.List a
reverseL xs = go [] xs
  where
    go : (1 _ : Lin.List a) -> (1 _ : Lin.List a) -> Lin.List a
    go acc []        = acc
    go acc (x :: ys) = go (x :: acc) ys

mapAccumL : (s -> (1 _ : a) -> (s, b)) -> s -> (1 _ : Lin.List a) -> (s, Lin.List b)
mapAccumL f st [] = (st, [])
mapAccumL f st (x :: xs) =
  let (st', y)  = f st x
      (st'', ys) = mapAccumL f st' xs
  in (st'', y :: ys)
