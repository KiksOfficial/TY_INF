module K12
 
import Data.IOArray
import Data.List
import System.Random
 
%hide Builtin.infixr.(#)
%hide Builtin.DPair.(#)
%hide Builtin.swap
%hide Data.List.partition
 
export infix 7 #
 
data L : Type -> Type -> Type where
    (#) : (1 _ : a) -> b -> L a b
 
    -- Konstrueerimine: lineaarset resrurssi saab panna esimeseks
    -- komponendiks, aga siis on terve paar lineaarne.
 
    -- Mustrisobitusel: kui kogu paar peab olema lineaarne, siis
    -- selle esimene komponent on lineaarne.
 
(Show a, Show b) => Show (L a b) where
    show (x # y) = show x ++ " # " ++ show y
 
(Eq a, Eq b) => Eq (L a b) where
    (x#y) == (z#w) = x==z && y==w
 
-- Lihtsustus: Double-te massiivid (indekseeritud Int-dega)
 
export
interface Array arr where
    write  : (1 a : arr) -> Int -> Double -> arr
    read   : (1 a : arr) -> Int -> L arr Double
    size   : (1 a : arr) -> L arr Int
    withArray : Int -> ((1 a : arr) -> L arr c) -> c    
 
 
export
Array (List Double, Int) where
    write (xs, n) i y = (writeList xs i y, n)
        where writeList : List Double -> Int -> Double -> List Double
              writeList [] k y = replicate (cast k) 0 ++ [y]
              writeList (_ :: xs) 0  y = y :: xs
              writeList (x :: xs) k y = x :: writeList xs (k-1) y
 
    read (x, n) i = (x, n) # readList x i
        where readList : List Double -> Int -> Double
              readList [] k = 0
              readList (x ::  _) 0 = x
              readList (_ :: xs) k = readList xs (k-1)
 
    size (xs, n) = (xs, n) # n
 
    withArray n f =
        let _ # x = f ([], n) in x
 
export
data LinArray = MkLinArray (IOArray Double)
 
 
export
Array (LinArray, Int) where
    withArray n f =
        unsafePerformIO (do a <- newArray (cast n)
                            let (_ # r) = f (MkLinArray a, n)
                            pure r )
 
    size (MkLinArray a, n) = (MkLinArray a, n) # n
 
    write (MkLinArray a, n) i v =
        unsafePerformIO (do ok <- writeArray a (cast i) v
                            pure (MkLinArray a, n))
    read (MkLinArray a, n) i =
        unsafePerformIO (do r <- readArray a (cast i)
                            case r of
                                Just v  => pure ((MkLinArray a, n) # v)
                                Nothing => pure ((MkLinArray a, n) # 0))
 
withLinArray : Int -> ((1 _ : (LinArray, Int)) -> L (LinArray, Int) c) -> c
withLinArray = withArray
 
withListArray : Int -> ((1 _ : (List Double, Int)) -> L (List Double, Int) c) -> c
withListArray = withArray
 
 
toList : Array arr => (1 src: arr) -> L arr (List Double)
toList a =
    let a # n = size a in
    h (n-1) a []
 
 
        where h : Int -> (1 src: arr) -> List Double -> L arr (List Double)
              h j a acc =
                if j<0 then a # acc else
                let a # x = read a j in
                h (j-1) a (x::acc)
 
copyList : Array arr => List Double -> (1 src: arr) -> arr
copyList xs a = h 0 xs a
 
        where h : Int -> List Double -> (1 src : arr) -> arr
              h i [] a = a
              h i (x :: xs) a = h (i+1) xs (write a i x)
 
minDouble : Double
minDouble = -1.7976931348623157e+308
 
maxDouble : Double
maxDouble = 1.7976931348623157e+308
 
test : (List Double, Int)
test = ([10.0,11.0,12.0,13.0,14.0],5)

vaheta : Array arr => Int -> Int -> (1 _ : arr) -> arr
vaheta i j a = 
  let (a # tmp1) = read a i
      (a # tmp2) = read a j

      a = write a i tmp2
      a = write a j tmp1
  in a

sumArray : Array arr => Int -> (1 _ : arr) -> L arr Double
sumArray n a = 
  if n <= 0 then
            let (a # x) = read a n in a # x
    else
      let
        (a # acc) = sumArray (n-1) a 
        (a # x) = read a n
      in a # (acc + x)

withLinTestArray :  (((1 _ : (LinArray, Int)) -> L (LinArray, Int) c)) -> c
withLinTestArray f =
    withLinArray (snd test) (\a => f (copyList (fst test) a))

rev : Array arr => (1 _ : arr) -> arr
rev a =
    let a # n = size a in
    f 0 (n-1) a
     where f : Int -> Int -> (1 _ : arr) -> arr
           f i j a = 
             if i < j then
              let
                  (a # x) = read a i
                  (a # y) = read a j

                  a = write a j x
                  a = write a i y
              in f (i + 1) (j-1) a

            else a

mapArray : Array arr => (Double -> Double) -> (1 _ : arr) -> arr
mapArray f a =
    let a # n = size a in
    g (n-1) a
    where g : Int -> (1 _ : arr) -> arr
          g n a =
            if n < 0
               then a
               else let a = g (n-1) a
                        (a # x) = read a n
                    in write a n (f x)

foldArray : Array arr => (acc -> Double -> acc) -> acc -> (1 _ : arr) -> L arr acc
foldArray f x a =
    let a # n = size a in
    h (n-1) a
    where h : Int -> (1 _ : arr) -> L arr acc
          h n a = 
            if n < 0 then a # x
              else let (a # x) = h (n-1) a
                       (a # y) = read a n
                  in a # (f x y)

normalize : Array arr => (1 _ : arr) -> L arr (Double,Double)
normalize a = 
  let a # n = size a in
      if n <= 0 then a # (0.0, 0.0) else
        let (a # fst) = read a 0
            (a # (v,s)) = foldArray (\(vaike, suur), x => (min vaike x, max suur x)) (fst, fst) a
            diff = s - v
            a = mapArray (\x => if diff == 0.0 then 0.0 else (x-v)/diff) a
        in a # (v, s)
