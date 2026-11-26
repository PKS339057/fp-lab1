module Main (main) where

import qualified Euler.Problem06 as P06
import qualified Euler.Problem15 as P15

main :: IO ()
main = do
  mapM_ (printProblem "6" 100) P06.variants
  mapM_ (printProblem "15" 20) P15.variants

printProblem :: String -> Integer -> (String, Integer -> Integer) -> IO ()
printProblem number n (name, solve) =
  putStrLn (number ++ " " ++ name ++ " " ++ show (solve n))
