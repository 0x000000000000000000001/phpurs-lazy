module Test.Main where

import Prelude

import Data.Foldable (foldl, foldr)
import Data.Lazy (Lazy, defer, force)
import Data.Traversable (traverse)
import Effect (Effect)
import Effect.Console (log)
import Effect.Ref as Ref
import Effect.Unsafe (unsafePerformEffect)
import Test.Assert (assert, assertEqual)

main :: Effect Unit
main = do
  log "Data.Lazy: defer, force, and single-evaluation memoization"
  evals <- Ref.new 0
  let
    lazyVal :: Lazy Int
    lazyVal = defer \_ -> unsafePerformEffect do
      Ref.modify_ (_ + 1) evals
      pure 42

  -- Must not have evaluated before force.
  assertEqual { expected: 0, actual: unsafePerformEffect (Ref.read evals) }
  assertEqual { expected: 42, actual: force lazyVal }
  assertEqual { expected: 1, actual: unsafePerformEffect (Ref.read evals) }
  -- Subsequent forces must return memoized result without re-running thunk.
  assertEqual { expected: 42, actual: force lazyVal }
  assertEqual { expected: 42, actual: force lazyVal }
  assertEqual { expected: 1, actual: unsafePerformEffect (Ref.read evals) }

  log "Data.Lazy: Functor, Apply, Bind, Eq, Ord, Semigroup, Monoid, Semiring, Ring"
  let
    a = defer \_ -> 10
    b = defer \_ -> 32
  assertEqual { expected: 20, actual: force (map (_ * 2) a) }
  assertEqual { expected: 42, actual: force ((+) <$> a <*> b) }
  assertEqual { expected: 42, actual: force (a >>= \x -> defer \_ -> x + 32) }
  assert $ a == defer \_ -> 10
  assert $ a /= b
  assertEqual { expected: LT, actual: compare a b }
  assertEqual { expected: 42, actual: force (a + b) }
  assertEqual { expected: 320, actual: force (a * b) }
  assertEqual { expected: 22, actual: force (b - a) }
  assertEqual { expected: "hello world", actual: force ((defer \_ -> "hello ") <> (defer \_ -> "world")) }
  assertEqual { expected: "", actual: force (mempty :: Lazy String) }
  assertEqual { expected: "(defer \\_ -> 10)", actual: show a }

  log "Data.Lazy: Foldable and Traversable"
  assertEqual { expected: 15, actual: foldl (+) 5 a }
  assertEqual { expected: 15, actual: foldr (+) 5 a }
  trav <- traverse (\x -> pure (x + 1)) a
  assertEqual { expected: 11, actual: force trav }

  log "All Data.Lazy tests passed."
