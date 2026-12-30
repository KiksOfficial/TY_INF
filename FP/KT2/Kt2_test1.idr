module Kt2_test1
import Data.String
import Data.Vect

-- Ülesanne 3 (IO)
-- Kirjuta Idrises protseduur `sumInput`, mis loeb ridahaaval kasutaja sisestatud
-- täisarve (kasuta funktsiooni `stringToInt : String -> Int` või `cast`), kuni
-- kasutaja sisestab rea "stop". Seejärel väljastab protseduur sisestatud
-- arvude summa ja keskmise (või lihtsalt summa ja arvude koguse).
--
-- Näide:
-- Main> :exec sumInput
-- 10
-- 5
-- 3
-- stop
-- Summa: 18
-- Kogus: 3
-- ============================================================================

sumInput : Integer -> IO ()
sumInput acc = do
  sisend <- getLine
  if sisend == ""
    then putStrLn (show acc)
    else sumInput (acc + cast sisend)
-- ============================================================================
-- Ülesanne 4 (Vect ja pikkuse arvutamine)
-- Kirjuta funktsioon `stutter`, mis dubleerib vektori iga elemendi.
-- Määra ise sobiv tagastustüübi pikkus (kas abifunktsiooniga või tehtega).
--
-- Näited:
-- stutter [1, 2, 3] == [1, 1, 2, 2, 3, 3]
-- stutter ["a", "b"] == ["a", "a", "b", "b"]
-- stutter [] == []
-- ============================================================================

dupLen : Nat -> Nat
dupLen 0 = 0
dupLen (S k) = S (S (dupLen k))

stutter : Vect n a -> Vect (dupLen n) a
stutter [] = []
stutter (x :: xs) = x :: x :: (stutter xs)

-- ============================================================================
-- Ülesanne 5 (Vect ja indeksid)
-- Kirjuta funktsioon `replaceAt`, mis asendab vektoris elemendi etteantud
-- indeksil `k` uue väärtusega, ning funktsioon `takePrefix`, mis võtab
-- vektorist esimesed `k` elementi.
--
-- Näited:
-- replaceAt 2 'X' ['a', 'b', 'c', 'd'] == ['a', 'b', 'X', 'd']
-- takePrefix 2 ['a', 'b', 'c', 'd'] == ['a', 'b']
-- ============================================================================

replaceAt' : (k : Nat) -> a -> Vect (k + 1 + n) a -> Vect (k + 1 + n) a
replaceAt' 0 val (x::xs) = val :: xs
replaceAt' (S k) val (x::xs) = x :: replaceAt' k val xs

takePrefix : (k : Nat) -> Vect (k + n) a -> Vect k a
takePrefix 0 (x::xs) = []
takePrefix (S k) (x::xs) = x :: takePrefix k xs
takePrefix 0 [] = []

-- ============================================================================
-- Ülesanne 6 (Lineaarsed tüübid)
-- Kasuta samu lineaarseid definitsioone nagu eelmises töös:
-- ============================================================================

add : (1 _ : Nat) -> (1 _ : Nat) -> Nat
add x 0 = x
add 0 (S k) = S k
add (S j) (S k) = 2 + j + k

mul : (1 _ : Nat) -> (1 _ : Nat) -> Nat
mul 0 0 = 0
mul (S k) 0 = 0
mul 0 (S k) = 0
mul (S j) (S k) = (S j) * (S k)


namespace Lin
    public export
    data List : Type -> Type where
        Nil  : Lin.List a
        (::) : (1 _ : a) -> (1 _ : Lin.List a) -> Lin.List a

-- a) `zipWithL` -- võtab kaks ühepikkust lineaarset listi (või peatub lühema
-- lõpus, hävitades ülejäänu, kui tüüp lubab — siin eeldame, et mõlemad listid
-- tarbitakse täielikult ära, st rakendatakse paarikaupa kuni mõlemad on tühjad,
-- või kasutame Vect-i). Teeme lineaarse `mapL`: rakendab lineaarse funktsiooni
-- igale lineaarse listi elemendile.
--

-- Näide:
-- Main> mapL (\x => add x 1) [10, 20, 30]
-- [11, 21, 31]

mapL : ((1 _ : a) -> b) -> (1 _ : Lin.List a) -> Lin.List b
mapL f [] = []
mapL f (x :: y) = f x :: mapL (\1 z => f z) y

-- b) `foldrL` -- parempoolne fold lineaarse listi ja lineaarse akumulaatori jaoks.
-- Pane tähele, et funktsioon `f` peab ära tarbima nii elemendi kui akumulaatori!
--
-- Näide:
-- Main> foldrL (\x, acc => add x acc) 0 [1, 2, 3, 4]
-- 10

foldrL : ((1 _ : a) -> (1 _ : b) -> b) -> (1 _ : b) -> (1 _ : Lin.List a) -> b
foldrL f acc [] = acc
foldrL f acc (x :: y) = f x (foldrL f acc y)

