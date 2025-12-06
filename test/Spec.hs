module Main where

import Test.QuickCheck
import qualified Set as S
import Data.Hashable (Hashable)
import Data.List (nub)

instance (Eq a, Hashable a, Arbitrary a) => Arbitrary (S.Set a) where
  arbitrary = S.fromList <$> arbitrary

prop_sizeCorrectness :: [Int] -> Bool
prop_sizeCorrectness xs =
  S.size (S.fromList xs) == length (nub xs)

prop_insertMember :: Int -> S.Set Int -> Bool
prop_insertMember x s = S.member x (S.insert x s)

prop_deleteNotMember :: Int -> S.Set Int -> Bool
prop_deleteNotMember x s =
  let s' = S.insert x s
  in S.notMember x (S.delete x s')

prop_unionMember :: Int -> S.Set Int -> S.Set Int -> Bool
prop_unionMember x a b =
  S.member x (S.union a b) == (S.member x a || S.member x b)

main :: IO ()
main = do
  putStrLn "Testing Monoid laws for Set ..."
  quickCheck (S.propMonoidLeftId        :: S.Set Int -> Bool)
  quickCheck (S.propMonoidRightId       :: S.Set Int -> Bool)
  quickCheck (S.propMonoidAssociativity :: S.Set Int -> S.Set Int -> S.Set Int -> Bool)


  putStrLn "Testing size correctness..."
  quickCheck (prop_sizeCorrectness :: [Int] -> Bool)

  putStrLn "Testing insert..."
  quickCheck (prop_insertMember :: Int -> S.Set Int -> Bool)

  putStrLn "Testing delete..."
  quickCheck (prop_deleteNotMember :: Int -> S.Set Int -> Bool)

  putStrLn "Testing union..."
  quickCheck (prop_unionMember :: Int -> S.Set Int -> S.Set Int -> Bool)