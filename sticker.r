
library(ggplot2)
+ library(showtext)
+ library(sysfonts)
+ 
+ font_add_google("Fredoka", "fredoka")
+ showtext_auto()
+ showtext_opts(dpi = 300)
+ set.seed(2026)
+ 
+ # ---- colors (change these to swap the palette) ----
+ fill_col    <- "#bbf71b"   # blocks
+ border      <- "#1F3A5F"   # edge
+ garment_col <- "#EB4FEE"   # T-shirt, dress, pants
+ detail_col  <- "white"     # stripes, belt, collars
+ navy        <- "#1F3A5F"   # text
+ 
+ # ---- block settings ----
+ cell <- 0.14    # block size (smaller = finer blocks)
+ mid  <- 0.55    # where color turns to white (0 = bottom, 1 = top)
+ k    <- 9       # steepness (lower = longer, scattered transition)
+ flip <- FALSE   # TRUE puts white at the bottom
+ 
+ # ---- hexagon (pointy-top) ----
+ cx <- 5; cy_hex <- 5; R <- 5.6
+ half_w <- function(dy) ifelse(abs(dy) <= R / 2, sqrt(3) / 2 * R, sqrt(3) * (R - abs(dy)))
+ 
+ g <- expand.grid(x = seq(cx - 5, cx + 5, by = cell),
+                  y = seq(cy_hex - R, cy_hex + R, by = cell))
+ g <- g[abs(g$x - cx) <= half_w(g$y - cy_hex), ]
+ 
+ u <- (g$y - min(g$y)) / (max(g$y) - min(g$y))
+ if (flip) u <- 1 - u
+ p_white  <- plogis(k * (u - mid))
+ is_white <- runif(nrow(g)) < p_white
+ 
+ # colored blocks get a slight random tint for texture
+ tint     <- runif(nrow(g), 0, 0.25)
+ fill_rgb <- col2rgb(fill_col)[, 1]
+ tinted   <- rgb(fill_rgb[1] + (255 - fill_rgb[1]) * tint,
+                 fill_rgb[2] + (255 - fill_rgb[2]) * tint,
+                 fill_rgb[3] + (255 - fill_rgb[3]) * tint,
+                 maxColorValue = 255)
+ g$col <- ifelse(is_white, "white", tinted)
+ 
+ ang <- (90 + 60 * (0:5)) * pi / 180
+ hex_outline <- data.frame(x = cx + R * cos(ang), y = cy_hex + R * sin(ang))
+ 
+ # ---- garments ----
+ place <- function(d, cx, id, s = 0.9, cy = 3.8) {
+   data.frame(x = cx + s * d$x, y = cy + s * d$y, id = id)
+ }
+ seg <- function(x, xend, y, yend, cx, s = 0.9, cy = 3.8) {
+   data.frame(x = cx + s * x, xend = cx + s * xend,
+              y = cy + s * y, yend = cy + s * yend)
+ }
+ neck <- function(w, drop) {
+   nx <- seq(w, -w, length.out = 20)
+   data.frame(x = nx, y = 1.5 - drop * (1 - (nx / w)^2))
+ }
+ 
+ shirt <- rbind(
+   data.frame(x = c(-0.45, -1.0, -1.4, -1.05, -0.8, -0.8,  0.8, 0.8, 1.05, 1.4, 1.0, 0.45),
+              y = c( 1.5,   1.3,  0.6,  0.2,   0.5, -1.5, -1.5, 0.5,  0.2, 0.6, 1.3,  1.5)),
+   neck(0.45, 0.4)
+ )
+ dress <- rbind(
+   data.frame(x = c(-0.4, -0.75, -0.5, -0.45, -1.3, 1.3, 0.45, 0.5, 0.75, 0.4),
+              y = c( 1.5,  1.35,  0.7,  0.1, -1.5, -1.5, 0.1, 0.7, 1.35, 1.5)),
+   neck(0.4, 0.35)
+ )
+ pants <- data.frame(
+   x = c(-0.8, 0.8, 0.95, 0.1, 0, -0.1, -0.95),
+   y = c( 1.5, 1.5, -1.5, -1.5, -0.1, -1.5, -1.5)
+ )
+ 
+ polys     <- rbind(place(shirt, 2, 1), place(dress, 5, 2), place(pants, 8, 3))
+ necklines <- rbind(place(neck(0.45, 0.4), 2, 1), place(neck(0.4, 0.35), 5, 2))
+ 
+ detail_lines <- rbind(
+   seg(-0.8, 0.8, -0.5, -0.5, 2),   # shirt stripes
+   seg(-0.8, 0.8, -1.0, -1.0, 2),
+   seg(-0.8, 0.8,  1.2,  1.2, 8),   # pants waistband
+   seg( 0,   0,    1.2, -0.1, 8)    # pants fly
+ )
+ belt <- seg(-0.46, 0.46, 0.1, 0.1, 5)
+ 
+ # ---- plot ----
+ p <- ggplot() +
+   geom_tile(data = g, aes(x, y, fill = col), width = cell, height = cell) +
+   scale_fill_identity() +
+   geom_polygon(data = hex_outline, aes(x, y), fill = NA,
+                color = border, linewidth = 3) +
+   geom_polygon(data = polys, aes(x, y, group = id), fill = garment_col) +
+   geom_segment(data = detail_lines, aes(x = x, xend = xend, y = y, yend = yend),
+                color = navy, linewidth = 1.6) +
+   geom_segment(data = belt, aes(x = x, xend = xend, y = y, yend = yend),
+                color = navy, linewidth = 2.2) +
+   geom_path(data = necklines, aes(x, y, group = id), color = detail_col,
+             linewidth = 2, lineend = "round") +
+   annotate("text", x = 5, y = 7.4, label = "shoppingwords",
+            color = navy, size = 9, family = "fredoka", fontface = "bold") +
+   annotate("text", x = 5, y = 1.2, label = "Turkish E-Commerce Data",
+            color = navy, size = 3, family = "fredoka", fontface = "bold") +
+   coord_fixed(xlim = c(0, 10), ylim = c(-0.7, 10.7), expand = FALSE) +
+   theme_void() +
+   theme(plot.margin = margin(0, 0, 0, 0))
+ 
+ p  # preview
+ 
+ ggsave("shoppingwords_hex.png", p, width = 4.39, height = 5.0,
+        dpi = 300, bg = "transparent")


##################################################################################
#including women bag and men shoes
library(ggplot2)
library(showtext)
library(sysfonts)

# font with fallback so a slow download can't hang the script
options(timeout = 10)
ok  <- tryCatch({ font_add_google("Fredoka", "fredoka"); TRUE },
                error = function(e) FALSE)
fam <- if (ok) "fredoka" else "sans"
showtext_auto()
showtext_opts(dpi = 300)
set.seed(2026)

# ---- colors ----
fill_col    <- "#bbf71b"   # blocks
border      <- "#1F3A5F"   # edge
garment_col <- "#EB4FEE"   # T-shirt, dress, pants, bag, shoe soles
detail_col  <- "white"     # collars, laces, clasp
navy        <- "#1F3A5F"   # text, stripes, belt, shoes, bag details

# ---- block settings ----
cell <- 0.14
mid  <- 0.55
k    <- 9
flip <- FALSE

# ---- hexagon (pointy-top) ----
cx <- 5; cy_hex <- 5; R <- 5.6
half_w <- function(dy) ifelse(abs(dy) <= R / 2, sqrt(3) / 2 * R, sqrt(3) * (R - abs(dy)))

g <- expand.grid(x = seq(cx - 5, cx + 5, by = cell),
                 y = seq(cy_hex - R, cy_hex + R, by = cell))
g <- g[abs(g$x - cx) <= half_w(g$y - cy_hex), ]

u <- (g$y - min(g$y)) / (max(g$y) - min(g$y))
if (flip) u <- 1 - u
p_white  <- plogis(k * (u - mid))
is_white <- runif(nrow(g)) < p_white

tint     <- runif(nrow(g), 0, 0.25)
fill_rgb <- col2rgb(fill_col)[, 1]
tinted   <- rgb(fill_rgb[1] + (255 - fill_rgb[1]) * tint,
                fill_rgb[2] + (255 - fill_rgb[2]) * tint,
                fill_rgb[3] + (255 - fill_rgb[3]) * tint,
                maxColorValue = 255)
g$col <- ifelse(is_white, "white", tinted)

ang <- (90 + 60 * (0:5)) * pi / 180
hex_outline <- data.frame(x = cx + R * cos(ang), y = cy_hex + R * sin(ang))

# ---- helpers ----
place <- function(d, cx, id, s = 0.9, cy = 5.0) {
  data.frame(x = cx + s * d$x, y = cy + s * d$y, id = id)
}
seg <- function(x, xend, y, yend, cx, s = 0.9, cy = 5.0) {
  data.frame(x = cx + s * x, xend = cx + s * xend,
             y = cy + s * y, yend = cy + s * yend)
}
neck <- function(w, drop) {
  nx <- seq(w, -w, length.out = 20)
  data.frame(x = nx, y = 1.5 - drop * (1 - (nx / w)^2))
}

# ---- clothes (top row) ----
shirt <- rbind(
  data.frame(x = c(-0.45, -1.0, -1.4, -1.05, -0.8, -0.8,  0.8, 0.8, 1.05, 1.4, 1.0, 0.45),
             y = c( 1.5,   1.3,  0.6,  0.2,   0.5, -1.5, -1.5, 0.5,  0.2, 0.6, 1.3,  1.5)),
  neck(0.45, 0.4)
)
dress <- rbind(
  data.frame(x = c(-0.4, -0.75, -0.5, -0.45, -1.3, 1.3, 0.45, 0.5, 0.75, 0.4),
             y = c( 1.5,  1.35,  0.7,  0.1, -1.5, -1.5, 0.1, 0.7, 1.35, 1.5)),
  neck(0.4, 0.35)
)
pants <- data.frame(
  x = c(-0.8, 0.8, 0.95, 0.1, 0, -0.1, -0.95),
  y = c( 1.5, 1.5, -1.5, -1.5, -0.1, -1.5, -1.5)
)

polys     <- rbind(place(shirt, 2, 1), place(dress, 5, 2), place(pants, 8, 3))
necklines <- rbind(place(neck(0.45, 0.4), 2, 1), place(neck(0.4, 0.35), 5, 2))

detail_lines <- rbind(
  seg(-0.8, 0.8, -0.5, -0.5, 2),   # shirt stripes
  seg(-0.8, 0.8, -1.0, -1.0, 2),
  seg(-0.8, 0.8,  1.2,  1.2, 8),   # pants waistband
  seg( 0,   0,    1.2, -0.1, 8)    # pants fly
)
belt <- seg(-0.46, 0.46, 0.1, 0.1, 5)

# ---- men's dress shoes (side view, toe to the right) ----
shoe_upper <- data.frame(
  x = c(-1.1, -1.1, -0.9, -0.2, 0.1, 0.7, 1.0, 1.12, 1.12),
  y = c( 0.0,  0.55, 0.68, 0.72, 0.45, 0.32, 0.22, 0.1,  0.0)
)
shoe_sole <- data.frame(
  x = c(-1.15, 1.15, 1.15, -0.55, -0.55, -1.15),
  y = c( 0.0,  0.0, -0.14, -0.14, -0.28, -0.28)
)
lace_x <- c(0.0, 0.25, 0.5)
lace_y <- c(0.54, 0.42, 0.365)

shoe_x <- c(6.5, 6.8)
shoe_y <- c(2.85, 2.15)
shoe_s <- 0.65

shoes_upper <- do.call(rbind, lapply(1:2, function(i)
  place(shoe_upper, shoe_x[i], 10 + i, shoe_s, shoe_y[i])))
shoes_sole <- do.call(rbind, lapply(1:2, function(i)
  place(shoe_sole, shoe_x[i], 20 + i, shoe_s, shoe_y[i])))
laces <- do.call(rbind, lapply(1:2, function(i)
  seg(lace_x, lace_x - 0.05, lace_y, lace_y - 0.18, shoe_x[i], shoe_s, shoe_y[i])))

# ---- women's handbag (front view: body, top handle, flap, clasp) ----
bag_body  <- data.frame(x = c(-0.95, 0.95, 0.8, -0.8), y = c(-0.7, -0.7, 0.3, 0.3))
bag_flap  <- data.frame(x = c(-0.8, 0.8, 0.6, -0.6),   y = c(0.3, 0.3, -0.2, -0.2))
tt        <- seq(pi, 0, length.out = 30)
bag_handle <- data.frame(x = 0.45 * cos(tt), y = 0.3 + 0.65 * sin(tt))

bag_x <- 3.0; bag_y <- 2.65; bag_s <- 0.9
bag_body_p   <- place(bag_body,   bag_x, 31, bag_s, bag_y)
bag_flap_p   <- place(bag_flap,   bag_x, 32, bag_s, bag_y)
bag_handle_p <- place(bag_handle, bag_x, 33, bag_s, bag_y)
bag_clasp    <- data.frame(x = bag_x, y = bag_y + bag_s * -0.2)

# ---- plot ----
p <- ggplot() +
  geom_raster(data = g, aes(x, y, fill = col)) +
  scale_fill_identity() +
  geom_polygon(data = hex_outline, aes(x, y), fill = NA,
               color = border, linewidth = 3) +
  # clothes
  geom_polygon(data = polys, aes(x, y, group = id), fill = garment_col) +
  geom_segment(data = detail_lines, aes(x = x, xend = xend, y = y, yend = yend),
               color = navy, linewidth = 1.6) +
  geom_segment(data = belt, aes(x = x, xend = xend, y = y, yend = yend),
               color = navy, linewidth = 2.2) +
  geom_path(data = necklines, aes(x, y, group = id), color = detail_col,
            linewidth = 2, lineend = "round") +
  # handbag
  geom_path(data = bag_handle_p, aes(x, y), color = navy,
            linewidth = 2.5, lineend = "round") +
  geom_polygon(data = bag_body_p, aes(x, y), fill = garment_col) +
  geom_polygon(data = bag_flap_p, aes(x, y), fill = navy) +
  geom_point(data = bag_clasp, aes(x, y), shape = 21, fill = detail_col,
             color = garment_col, size = 3.5, stroke = 1) +
  # shoes
  geom_polygon(data = shoes_sole, aes(x, y, group = id), fill = garment_col) +
  geom_polygon(data = shoes_upper, aes(x, y, group = id), fill = navy) +
  geom_segment(data = laces, aes(x = x, xend = xend, y = y, yend = yend),
               color = detail_col, linewidth = 1) +
  # text
  annotate("text", x = 5, y = 7.7, label = "shoppingwords",
           color = navy, size = 9, family = fam, fontface = "bold") +
  annotate("text", x = 5, y = 1.1, label = "Turkish E-Commerce Data",
           color = navy, size = 3, family = fam, fontface = "bold") +
  coord_fixed(xlim = c(0, 10), ylim = c(-0.7, 10.7), expand = FALSE) +
  theme_void() +
  theme(plot.margin = margin(0, 0, 0, 0))

ggsave("shoppingwords.png", p, width = 4.39, height = 5.0,
       dpi = 300, bg = "transparent")
       
