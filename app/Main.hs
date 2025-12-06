module Main (main) where

import Set

main :: IO ()
main = do
    let s1 :: Set Int
        s1 = fromList [1,2,2,3,4,4,4]

        s2 :: Set Int
        s2 = fromList [2,4,5]

    putStrLn "Set 1:"
    print (toList s1)

    putStrLn "Set 2:"
    print (toList s2)

    putStrLn "Union:"
    print (toList $ union s1 s2)

    putStrLn "Intersection:"
    print (toList $ intersection s1 s2)

    putStrLn "Difference:"
    print (toList $ difference s1 s2)

    putStrLn "Filter (>3) on s1:"
    print (toList $ filterSet (>3) s1)

    putStrLn "Map (*10) on s1:"
    print (toList $ mapSet (*10) s1)