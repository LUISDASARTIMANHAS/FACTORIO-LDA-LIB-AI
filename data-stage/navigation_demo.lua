local logger = require("algorithms.logger")

logger.write("data-stage.navigation_demo", "started")

data:extend({
    {
        type = "simple-entity",
        name = "lda-ai-navigation-marker",
        icon = "__base__/graphics/icons/steel-chest.png",
        icon_size = 64,
        flags = {
            "placeable-off-grid",
            "not-on-map",
            "not-blueprintable",
            "not-deconstructable",
            "not-flammable"
        },
        collision_box = {{-0.2, -0.2}, {0.2, 0.2}},
        selection_box = {{-0.3, -0.3}, {0.3, 0.3}},
        picture = {
            filename = "__base__/graphics/entity/steel-chest/steel-chest.png",
            priority = "extra-high",
            width = 66,
            height = 68,
            scale = 0.5,
            shift = {0, -0.25}
        }
    }
})

logger.write("data-stage.navigation_demo", "completed")
