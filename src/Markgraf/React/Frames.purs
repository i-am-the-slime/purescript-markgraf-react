-- | Single frames of a film, drawn at any time and any size into a canvas you own: no player on
-- | the page, nothing measured, no minimum size. For a scrub preview, a thumbnail, a still.
module Markgraf.React.Frames
  ( Frames
  , UseMarkgrafFrames
  , useMarkgrafFrames
  ) where

import Prelude

import Control.Promise (Promise, toAffE)
import Data.Time.Duration (Seconds(..))
import Effect.Aff (Aff)
import Effect.Uncurried (EffectFn2, EffectFn3, runEffectFn2, runEffectFn3)
import Markgraf.React.Types (Film, MarkgrafOptions, StepCue)
import Prim.Row (class Union)
import React.Basic.Hooks (Hook, unsafeHook)
import Unsafe.Coerce (unsafeCoerce)
import Web.HTML.HTMLCanvasElement (HTMLCanvasElement)

-- | The film, prepared once. `drawFrame` fills the whole canvas with the frame at that time, at the
-- | canvas's own size; until `ready`, the film's length is zero and it has no steps.
type Frames =
  { ready :: Boolean
  , duration :: Seconds
  -- | The film's steps, each with the time it starts at, as the player has them.
  , steps :: Array StepCue
  , drawFrame :: HTMLCanvasElement -> Seconds -> Aff Unit
  }

foreign import data UseMarkgrafFrames :: Type -> Type

-- | Prepares the film for single frames, and lets it go when the component goes. The options are
-- | the player's that matter for a picture: theme, colours, font, transparency.
useMarkgrafFrames :: forall given rest. Union given rest MarkgrafOptions => Film -> { | given } -> Hook UseMarkgrafFrames Frames
useMarkgrafFrames film options = unsafeHook (runEffectFn2 useMarkgrafFramesImpl film (unsafeCoerce options) <#> framesOf)
  where
  framesOf raw =
    { ready: raw.ready
    , duration: Seconds raw.duration
    , steps: raw.steps
    , drawFrame: \canvas (Seconds time) -> toAffE (runEffectFn3 raw.drawFrame canvas time {})
    }

type RawFrames = { ready :: Boolean, duration :: Number, steps :: Array StepCue, drawFrame :: EffectFn3 HTMLCanvasElement Number {} (Promise Unit) }

foreign import useMarkgrafFramesImpl :: EffectFn2 Film {} RawFrames
