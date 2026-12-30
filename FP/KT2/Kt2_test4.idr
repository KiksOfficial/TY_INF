import Data.Vect

prindi : List String -> IO ()
prindi [] = pure ()
prindi (x :: xs) = do
  putStrLn x
  prindi xs

acc_sisend : Bool -> List String -> IO ()
acc_sisend paaris acc = do
  sisend <- getLine
  if sisend == "" then do
    putStrLn "Paarisarvulised read:"
    prindi acc
    else
      acc_sisend (not paaris) (if paaris then sisend :: acc else acc)

paarisRead : IO ()
paarisRead = acc_sisend False []

pikkus : Nat -> Nat
pikkus 0 = 0
pikkus (S (S k)) = S(S (pikkus (S k)))
pikkus 1 = 1

partial
kordaPealeViimase : {n : Nat} -> Vect n a -> Vect (pikkus n) a
kordaPealeViimase [x] = [x]
kordaPealeViimase (x :: y :: xs) = x :: x :: (kordaPealeViimase (y :: xs))

lisaParast : (k : Nat) -> a -> Vect (k + 1 + n) a -> Vect (k + 2 + n) a
lisaParast 0 x (z :: xs) = (z :: x :: xs)
lisaParast (S k) x (y :: xs) = y :: lisaParast k x xs

asenda : (k : Nat) -> a -> Vect (k + 1 + n) a -> Vect (k + 1 + n) a
asenda 0 x (y :: xs) = x:: xs
asenda (S k) x (y :: xs) = y :: asenda k x xs

namespace Lin
    public export
    data List : Type -> Type where
        Nil  : Lin.List a
        (::) : (1 _ : a) -> (1 _ : Lin.List a) -> Lin.List a

mul : (1 x : Nat) -> (1 y : Nat) -> Nat
mul 0 0 = 0
mul (S k) 0 = 0
mul 0 (S k) = 0
mul (S j) (S k) = (S j) * (S k)

add : (1 _ : Nat) -> (1 _: Nat) -> Nat
add x 0 = x
add 0 (S k) = S k
add (S j) (S k) = 2+j+k



seqTagurpidi : (1 fs : Lin.List ((1 _ : a) -> a)) -> (1 alg : a) -> a
seqTagurpidi [] alg = alg
seqTagurpidi (x :: y) alg = x (seqTagurpidi y alg)

