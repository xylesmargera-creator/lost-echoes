extends Control

# On narrow screens the bottom of the speaker cabinets could end above
# the crowd. Extend only the deck sideways, preserving its aspect and anchor.
const LAST_SOLID_ROW := 916.0

func _ready() -> void:
    # The Compendium disables scenery processing and fits a fixed 1920x1080
    # composition. Its outer window dimensions do not describe the stage.
    if not can_process():
        return
    get_viewport().size_changed.connect(_fit_deck)
    _fit_deck()

func _fit_deck() -> void:
    var rect := get_viewport_rect().size
    var deck := $SpeakerDeck as TextureRect
    var image := deck.texture.get_size()
    var contact := image.y * float(deck.get("SurfaceRatio"))
    var below_feet := rect.y * 0.5 - 200.0
    var min_width := (below_feet + 2.0) * image.x / (LAST_SOLID_ROW - contact)
    deck.set("EdgeOverscan", maxf(8.0, (min_width - rect.x) * 0.5))
