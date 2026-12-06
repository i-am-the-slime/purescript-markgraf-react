-- | The player's controls and node views need Markgraf's stylesheet on the page once.
-- | It comes in as text, so this needs a bundler that imports CSS as text (`bun build` does).
module Markgraf.React.Stylesheet (installStylesheet) where

import Prelude

import Data.Foldable (for_)
import Data.Maybe (isNothing)
import Effect (Effect)
import Web.DOM.Document (createElement)
import Web.DOM.Element (setAttribute, toNode)
import Web.DOM.Node (appendChild, setTextContent)
import Web.DOM.ParentNode (QuerySelector(..), querySelector)
import Web.HTML (window)
import Web.HTML.HTMLDocument (head, toDocument, toParentNode)
import Web.HTML.HTMLElement as HTMLElement
import Web.HTML.Window (document)

-- | Adds the stylesheet to the page's head, unless it is there already.
installStylesheet :: Effect Unit
installStylesheet = do
  page <- window >>= document
  installed <- querySelector (QuerySelector "style[data-markgraf-react]") (toParentNode page)
  when (isNothing installed) do
    style <- createElement "style" (toDocument page)
    setAttribute "data-markgraf-react" "" style
    setTextContent markgrafCss (toNode style)
    head page >>= flip for_ \pageHead -> appendChild (toNode style) (HTMLElement.toNode pageHead)

foreign import markgrafCss :: String
