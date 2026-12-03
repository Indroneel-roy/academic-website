---
layout: post
title: "From 3D World to 2D Pixel: How a Camera Forms an Image"
date: 2026-12-03 19:58:00+0600
description: The pinhole camera, perspective and orthographic projection, the camera matrix P = K[R|t] and lens distortion. Part 2 of How a Camera Sees.
tags: computer-vision math
categories: how-a-camera-sees
related_posts: false
toc:
  sidebar: left
---

## A camera the size of a room

More than 2,000 years ago, people noticed something strange. Make a room completely dark, poke a tiny hole in one wall, and a picture of the outside world appears on the opposite wall, upside down. This is the **camera obscura**, Latin for "dark room", and every camera since works on the same idea.

This is **Part 2** of _How a Camera Sees_, a series on Andreas Geiger's Computer Vision course at the University of Tübingen. It covers section 2.2 of Lecture 2, _Geometric Image Formation_. In [Part 1a]({% post_url 2026-12-03-points-lines-infinity %}) and [Part 1b]({% post_url 2026-12-03-moving-shapes-homography %}) we built the tools: homogeneous coordinates and transformation matrices. Here we use them to answer one question: **where does a 3D point land in the image?**

## Why a small hole makes an image

Light bouncing off an object already carries its colour and brightness. The problem is that every spot on a wall receives light from _every_ part of the scene at once, so it all mixes into plain brightness.

A tiny hole fixes this. Light travels in **straight lines**, and through one tiny hole there is only **one straight path** from each point of the scene to the wall. So each spot on the wall receives light from just one spot of the scene, and the light is sorted into a picture. Because the rays cross at the hole, the picture is **upside down**: light from the top of a tree lands at the bottom of the wall.

{% include figure.liquid loading="eager" path="assets/img/how-a-camera-sees/pinhole.png" class="img-fluid rounded z-depth-1" zoomable=true caption="Rays cross at the pinhole, so the real image is upside down. The math uses a virtual image plane in front of the pinhole, where the image is upright." %}

In the math, the hole becomes the **camera centre**, the wall becomes the **image plane**, and the distance between them is the **focal length** $$f$$. To avoid the upside-down image, the math places a _virtual_ image plane at the same distance in front of the camera centre. It gives the same picture, just the right way up.

## Two projection models

A **projection model** is the rule for how 3D points land on the image. The lecture covers two.

**Orthographic projection.** All rays travel **parallel** to each other, straight onto the image plane. An object looks the same size no matter how far away it is. You simply drop the $$z$$ coordinate:

$$
\mathbf{x}_s = \begin{bmatrix} 1 & 0 & 0 \\ 0 & 1 & 0 \end{bmatrix} \mathbf{x}_c
\qquad\text{e.g.}\qquad (3, 5, 10) \rightarrow (3, 5)
$$

Here $$\mathbf{x}_c$$ is a point in **camera** coordinates and $$\mathbf{x}_s$$ is where it lands on the **screen** (the image). To get pixels instead of metres, multiply by a scale $$s$$ in pixels per metre. This is called _scaled orthography_.

**Perspective projection.** All rays pass through **one point**, the camera centre, just like the pinhole. Far things look smaller, and parallel lines meet at vanishing points. This is how normal cameras, phones and your own eyes work.

{% include figure.liquid loading="lazy" path="assets/img/how-a-camera-sees/projection-models.png" class="img-fluid rounded z-depth-1" zoomable=true caption="Two objects of the same size at different depths. Orthographic projection keeps them the same size; perspective makes the far one smaller." %}

The two are ends of one scale. The further away you stand and the more you zoom in, the more nearly parallel the rays become, so perspective slowly turns into orthographic. That is why a photo taken from far away with a strong zoom lens looks "flat".

**Which one to use?** Perspective is accurate for real cameras. Orthographic is much simpler, because there is no division, so it is a good approximation for far-away objects. A true orthographic camera exists only for small objects: a _telecentric lens_, used in factories to measure parts, since their size in the image does not change with distance.

## Perspective projection in math

With the camera centre at the origin and the image plane at distance $$f$$, similar triangles give

$$
x_s = f \, \frac{x_c}{z_c} \qquad\qquad y_s = f \, \frac{y_c}{z_c}
$$

The **division by $$z_c$$** is what makes far things small: double the distance and the point lands half as far from the centre.

Division is not a matrix operation, but homogeneous coordinates fix that, exactly as promised in Part 1a. Write the projection as a matrix and **divide by the last number at the end**:

$$
\tilde{\mathbf{x}}_s = \begin{bmatrix} f & 0 & 0 & 0 \\ 0 & f & 0 & 0 \\ 0 & 0 & 1 & 0 \end{bmatrix} \bar{\mathbf{x}}_c
= \begin{pmatrix} f x_c \\ f y_c \\ z_c \end{pmatrix}
\;\rightarrow\;
\left( \frac{f x_c}{z_c}, \; \frac{f y_c}{z_c} \right)
$$

One consequence is important: after projection, **the depth is lost**. The points $$(1, 2, 10)$$ and $$(2, 4, 20)$$ land on exactly the same pixel. A single photo cannot tell you how far away things are.

## Moving the origin: the principal point

The formula above puts pixel $$(0, 0)$$ at the **centre** of the image, so half the pixels would have negative coordinates. Real images are numbered from the **top-left corner**. The fix is to add a shift $$\mathbf{c} = (c_x, c_y)$$, called the **principal point**, which is usually the image centre:

$$
x_s = f \, \frac{x_c}{z_c} + c_x \qquad\qquad y_s = f \, \frac{y_c}{z_c} + c_y
$$

For a $$640 \times 480$$ image, $$\mathbf{c} = (320, 240)$$: the centre moves from $$(0, 0)$$ to $$(320, 240)$$, and the left edge from $$-320$$ to $$0$$.

All of the camera's inner settings go into one matrix, the **calibration matrix** $$\mathbf{K}$$:

$$
\mathbf{K} = \begin{bmatrix} f_x & s & c_x \\ 0 & f_y & c_y \\ 0 & 0 & 1 \end{bmatrix}
$$

Usually $$f_x = f_y = f$$, and the skew $$s$$ is 0 for modern cameras.

## The full camera: P = K[R | t]

So far the point was given in **camera** coordinates. In practice, points are known in **world** coordinates (say, "the corner of the room is the origin"), and the camera sits somewhere in that world, facing some direction. A point travels in two steps:

1. **World → camera** with $$[\mathbf{R} \mid \mathbf{t}]$$, the **extrinsics** or camera pose. $$\mathbf{R}$$ is where the camera faces, $$\mathbf{t}$$ is where it stands. This is the Euclidean transformation from Part 1b.
2. **Camera → pixels** with $$\mathbf{K}$$, the **intrinsics**: focal length and principal point.

Chained together:

$$
\tilde{\mathbf{x}}_s
= \begin{bmatrix} \mathbf{K} & \mathbf{0} \end{bmatrix}
\begin{bmatrix} \mathbf{R} & \mathbf{t} \\ \mathbf{0}^\top & 1 \end{bmatrix} \bar{\mathbf{x}}_w
= \mathbf{K} \begin{bmatrix} \mathbf{R} & \mathbf{t} \end{bmatrix} \bar{\mathbf{x}}_w
= \mathbf{P} \, \bar{\mathbf{x}}_w
$$

$$\mathbf{P}$$ is the $$3 \times 4$$ **projection matrix**: the complete camera in one matrix. You multiply $$\mathbf{K}$$ and $$[\mathbf{R} \mid \mathbf{t}]$$ once, and after that projecting any point is one multiplication and one division.

The extrinsics change when you **move or turn** the camera. The intrinsics change only when you **change the lens or zoom**.

**Example.** A camera at the world origin, facing straight ahead ($$\mathbf{R} = \mathbf{I}$$, $$\mathbf{t} = \mathbf{0}$$), with $$f = 100$$ and $$\mathbf{c} = (320, 240)$$. Project the world point $$(1, 2, 10)$$:

$$
\mathbf{P} \bar{\mathbf{x}}_w =
\begin{bmatrix} 100 & 0 & 320 & 0 \\ 0 & 100 & 240 & 0 \\ 0 & 0 & 1 & 0 \end{bmatrix}
\begin{pmatrix} 1 \\ 2 \\ 10 \\ 1 \end{pmatrix}
= \begin{pmatrix} 3300 \\ 2600 \\ 10 \end{pmatrix}
\;\rightarrow\; \text{divide by 10} \;\rightarrow\; (330, \, 260)
$$

The point lands on pixel $$(330, 260)$$. Move it twice as far away, to $$(1, 2, 20)$$, and it lands at $$(325, 250)$$: half as far from the centre.

## Going backwards: pixel plus depth

Since depth is lost, can we ever go back from a pixel to a 3D point? Only if we know the depth, for example from a depth sensor. The lecture's trick is to make $$\mathbf{P}$$ square by adding the row $$(0, 0, 0, 1)$$:

$$
\tilde{\mathbf{P}} = \begin{bmatrix} \mathbf{K} & \mathbf{0} \\ \mathbf{0}^\top & 1 \end{bmatrix}
\begin{bmatrix} \mathbf{R} & \mathbf{t} \\ \mathbf{0}^\top & 1 \end{bmatrix}
$$

Now the result has four numbers. Divide by the **third** one, and the fourth becomes $$1/z$$, the **inverse depth**:

$$
\tilde{\mathbf{P}} (1, 2, 10, 1)^\top = (3300, 2600, 10, 1)^\top \;\rightarrow\; (330, \, 260, \, 1, \, 0.1)
$$

Because $$\tilde{\mathbf{P}}$$ is square, it can be inverted. Multiply $$(330, 260, 1, 0.1)$$ by $$\tilde{\mathbf{P}}^{-1}$$ and divide by the last number, and you get the original point $$(1, 2, 10)$$ back.

## Lens distortion

The pinhole model says straight lines stay straight. Real lenses bend light slightly, so straight lines come out **curved**, mostly near the edges of the image. The main effect is **radial distortion**, which pushes points towards or away from the image centre:

$$
r^2 = x^2 + y^2 \qquad\qquad
\begin{pmatrix} x' \\ y' \end{pmatrix} = \left( 1 + \kappa_1 r^2 + \kappa_2 r^4 \right) \begin{pmatrix} x \\ y \end{pmatrix}
$$

Here $$x = x_c / z_c$$ and $$y = y_c / z_c$$ are the point after the perspective division, $$r$$ is its distance from the centre, and $$\kappa_1, \kappa_2$$ are numbers that belong to the lens. Near the centre $$r$$ is small and nothing moves; near the edges the effect grows. With $$\kappa_1 = -0.2$$, the point $$(0.1, 0)$$ barely moves, while $$(0.5, 0)$$ is pulled in to $$(0.475, 0)$$. The lecture adds a smaller **tangential** term for lenses that are slightly tilted, and then applies $$\mathbf{K}$$ as before.

{% include figure.liquid loading="lazy" path="assets/img/how-a-camera-sees/lens-distortion.png" class="img-fluid rounded z-depth-1" zoomable=true caption="A straight grid seen through three lenses. A negative κ₁ gives barrel distortion, a positive κ₁ gives pincushion distortion." %}

- **Barrel distortion** ($$\kappa_1 < 0$$): the image bulges outwards, typical of wide-angle and action cameras.
- **Pincushion distortion** ($$\kappa_1 > 0$$): the corners stretch outwards, typical of zoom lenses.

Once you know the $$\kappa$$ values, you can **undistort** the image and use the simple pinhole model again. You find them by **calibration**: photograph a checkerboard, whose lines you know are perfectly straight, and measure how curved they look. Very wide fisheye lenses bend too much for this formula and need their own model.

## Key ideas

1. **A pinhole sorts light.** Straight-line rays through one point turn a scene into an image, upside down on the real plane and upright on the virtual one.
2. **Perspective divides by depth.** $$x_s = f x_c / z_c$$, so far things look smaller and depth is lost. Orthographic is the simple, no-division approximation for far-away scenes.
3. **One matrix is the whole camera.** $$\mathbf{P} = \mathbf{K}[\mathbf{R} \mid \mathbf{t}]$$: extrinsics place the point relative to the camera, intrinsics turn it into pixels.
4. **Pixel plus depth gives 3D.** The square $$4 \times 4$$ version of $$\mathbf{P}$$ keeps the inverse depth and can be inverted.
5. **Real lenses bend lines.** Radial distortion is modelled with $$\kappa_1, \kappa_2$$ and removed after calibration.

## What's next

[Part 3]({% post_url 2026-12-03-light-materials-lenses %}) is about light instead of geometry: how surfaces reflect light, why cameras need lenses, and what aperture and depth of field do.

## Credits and further reading

This post follows section 2.2 of Lecture 2, _Image Formation_, in Prof. Andreas Geiger's Computer Vision course at the University of Tübingen. The diagrams are my own.

- [Computer Vision course page, with slides and lecture notes](https://uni-tuebingen.de/fakultaeten/mathematisch-naturwissenschaftliche-fakultaet/fachbereiche/informatik/lehrstuehle/autonomous-vision/lectures/computer-vision/) (University of Tübingen)
- [Richard Szeliski, Computer Vision: Algorithms and Applications](http://szeliski.org/Book/), chapter 2.1 on projections and lens distortion
- [Hartley and Zisserman, Multiple View Geometry in Computer Vision](https://www.robots.ox.ac.uk/~vgg/hzbook/), chapter 6 on camera models
