module Kt2_test5

import Data.Vect
import Data.String



add : (1 _ : Nat) -> (1 _: Nat) -> Nat
add x 0 = x
add 0 (S k) = S k
add (S j) (S k) = 2+j+k
 
mul : (1 _ : Nat) -> (1 _: Nat) -> Nat
mul 0 0 = 0
mul (S k) 0 = 0
mul 0 (S k) = 0
mul (S j) (S k) = (S j)*(S k)

namespace Lin
    public export
    data List : Type -> Type where
        Nil  : Lin.List a
        (::) : (1 _ : a) -> (1 _ : Lin.List a) -> Lin.List a


duplicateAt : (k : Nat) -> Vect (k + 1 + n) a -> Vect (k + 2 + n) a
duplicateAt 0 (x :: y :: xs) = x :: (x :: (y :: xs))
duplicateAt (S k) (x :: xs) = x :: (duplicateAt k xs)
duplicateAt 0 [x] = [x, x]

removeTwoAt : (k : Nat) -> Vect (k + 2 + n) a -> Vect (k + n) a
removeTwoAt 0 (x :: y  :: xs) = xs
removeTwoAt (S k) (x :: xs) = x :: removeTwoAt k xs

seqTagurpidi : (1 fs : Lin.List ((1 _ : a) -> a)) -> (1 x : a) -> a
seqTagurpidi [] x = x
seqTagurpidi (y :: z) x =  y (seqTagurpidi z x) 

foldLeftL : ((1 _ : a) -> (1 _ : b) -> a) ->
            (1 xs : Lin.List b) -> (1 acc : a) -> a
foldLeftL f [] acc = acc
foldLeftL f (x :: y) acc = foldLeftL f y (f acc x)



loePikkused : IO Nat
loePikkused = do
  rida <- getLine
  if rida == ""
    then pure 0
    else do
      ulejaanud <- loePikkused
      pure (length rida + ulejaanud)
