module KT2

import System.Random
import Data.String
import Data.Vect


-- Ülesanne 1

-- Kirjuta funktsioon flatten, mis lamendab vektorite-vektori vektoriks.

flatten : Vect n (Vect m a) -> Vect (n*m) a


-- Näiteks:
-- Main> flatten [[1,2,3], [4,5,6], [7,8,9]]
-- [1, 2, 3, 4, 5, 6, 7, 8, 9]
-- Main> flatten [[1], [2], [3]]
-- [1, 2, 3]
-- Main> flatten [[], [], [], []]
-- []
-- Main> flatten []
-- []



-- Ülesanne 2

-- Vaadake etteantud koodi ja defineerige funktsioon flattenL,
-- mis lamendab lineaarsete listide lineaarse listi lineaarseks listiks. 

-- etteantud kood:
namespace Lin
    public export
    data List : Type -> Type where
        Nil  : Lin.List a
        (::) : (1 _ : a) -> (1 _ : Lin.List a) -> Lin.List a
    export
    Eq a => Eq (Lin.List a) where
        Nil      == Nil       = True
        (x :: xs) == (y :: ys) = x == y && xs == ys
        _        == _         = False

-- Näited:
-- Main> flattenL [[1,2,3],[],[4,5],[6]]
-- [1, 2, 3, 4, 5, 6]
-- Main> flattenL [[1],[2],[3],[]]
-- [1, 2, 3]
-- Main> flattenL [[1],[],[2],[]]
-- [1, 2]

total
flattenL: (1 _ : Lin.List (Lin.List a)) -> Lin.List a
flattenL = ?flattenL_rhs



--  Ülesanne 3

-- Kirjuta protseduur mc c, nii et see genereerib n arvu paari (x,y), 
-- kus x ja y on vahemikust -32768-st 32768-ni.
-- 
-- Protseduur trükib välja arvu, mitme genereeritud paari puhul kehtib
-- x*x+y*y < 32768*32768 .

mc : Int -> IO ()
mc n = ?mc_rhs


-- Main> :exec (mc 100)
-- 76
-- Main> :exec (mc 100)
-- 80
-- Main> :exec (mc 100)
-- 77
-- Main> :exec (mc 10000)
-- 7872
-- Main> :exec (mc 100000)
-- 78267
