module Test.Main where

import Prelude

import Data.Maybe (Maybe(..))
import Data.Newtype (un)
import Data.Nullable (notNull, null)
import Data.Time.Duration (Seconds(..))
import Effect (Effect)
import Effect.Class (liftEffect)
import Effect.Ref as Ref
import Effect.Uncurried (mkEffectFn1, mkEffectFn2, runEffectFn1)
import Foreign.Object as Object
import Markgraf.React (Cue(..), CueId(..), NodeId(..), StepName(..), withoutBounce)
import Markgraf.React.Player (MarkgrafImpl, RawCue, controls)
import Test.Spec (Spec, describe, it)
import Test.Spec.Assertions (shouldEqual)
import Test.Spec.Reporter (consoleReporter)
import Test.Spec.Runner.Node (runSpecAndExitProcess)
import Unsafe.Coerce (unsafeCoerce)

main :: Effect Unit
main = runSpecAndExitProcess [ consoleReporter ] spec

spec :: Spec Unit
spec = describe "a mounted player" do

  it "tells step cues from token-line cues" do
    let player = controls (playerShowing [ stepCue, tokenLineCue ]) { nodeAt = mkEffectFn2 \_ _ -> pure null }
    (player.cues <#> kindOf) `shouldEqual` [ "step healthy", "token line 3" ]

  it "finds no box over empty space" do
    let player = controls (playerShowing []) { nodeAt = mkEffectFn2 \_ _ -> pure null }
    hit <- player.nodeAt { clientX: 1.0, clientY: 2.0 } # liftEffect
    hit `shouldEqual` Nothing

  it "finds the box under a point, with the boxes around it" do
    let player = controls (playerShowing []) { nodeAt = mkEffectFn2 \_ _ -> pure (notNull { node: NodeId "sched", path: [ NodeId "system" ] }) }
    hit <- player.nodeAt { clientX: 1.0, clientY: 2.0 } # liftEffect
    hit `shouldEqual` Just { node: NodeId "sched", path: [ NodeId "system" ] }

  it "hands a move only the options it was given" do
    given <- Ref.new [] # liftEffect
    let player = controls (playerShowing []) { playNext = mkEffectFn1 \options -> Ref.write (Object.keys (unsafeCoerce options)) given }
    player.playNext { duration: Seconds 0.8, easing: withoutBounce } # liftEffect
    keys <- Ref.read given # liftEffect
    keys `shouldEqual` [ "duration", "easing" ]

  it "hears of cues as they are entered" do
    heard <- Ref.new "" # liftEffect
    let player = controls (playerShowing []) { onCueEnter = mkEffectFn1 \entered -> runEffectFn1 entered stepCue $> pure unit }
    _ <- player.onCueEnter (kindOf >>> flip Ref.write heard) # liftEffect
    cue <- Ref.read heard # liftEffect
    cue `shouldEqual` "step healthy"

  where
  kindOf = case _ of
    Step step -> "step " <> un StepName step.name
    TokenLine line -> "token line " <> show line.lineIndex

stepCue :: RawCue
stepCue = unsafeCoerce { kind: "step", id: CueId "c1", index: 0, time: Seconds 0.0, endTime: Seconds 1.0, path: [], name: StepName "healthy" }

tokenLineCue :: RawCue
tokenLineCue = unsafeCoerce { kind: "tokenLine", id: CueId "c2", index: 1, time: Seconds 1.0, endTime: Seconds 2.0, path: [], tokenIndex: 0, lineIndex: 3, text: "", from: NodeId "a", to: NodeId "b" }

-- | A player that does nothing, with these cues.
playerShowing :: Array RawCue -> MarkgrafImpl
playerShowing cues =
  { elementRef: unsafeCoerce unit
  , viewLayer: unsafeCoerce unit
  , time: Seconds 0.0
  , keyframe: unsafeCoerce ""
  , playing: false
  , duration: Seconds 0.0
  , ready: true
  , cues
  , steps: []
  , play: pure unit
  , playWith: mkEffectFn1 \_ -> pure unit
  , pause: pure unit
  , toggle: pure unit
  , seek: mkEffectFn1 \_ -> pure unit
  , seekCue: mkEffectFn1 \_ -> pure unit
  , seekStep: mkEffectFn1 \_ -> pure unit
  , playToCue: mkEffectFn2 \_ _ -> pure unit
  , playToStep: mkEffectFn2 \_ _ -> pure unit
  , playNext: mkEffectFn1 \_ -> pure unit
  , playPrevious: mkEffectFn1 \_ -> pure unit
  , loopLines: mkEffectFn2 \_ _ -> pure unit
  , endLoop: pure unit
  , setSpeed: mkEffectFn1 \_ -> pure unit
  , onCueEnter: mkEffectFn1 \_ -> pure (pure unit)
  , onStepEnter: mkEffectFn2 \_ _ -> pure (pure unit)
  , onComplete: mkEffectFn1 \_ -> pure (pure unit)
  , nodeAt: mkEffectFn2 \_ _ -> pure null
  }
