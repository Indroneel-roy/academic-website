---
layout: post
title: "Moving Shapes: Transformations and Homography in Computer Vision"
date: 2026-12-03 19:50:00+0600
description: Translation, rotation, affine maps and the homography, the one matrix behind panoramas and scanner apps. Part 1b of How a Camera Sees.
tags: computer-vision math
categories: how-a-camera-sees
related_posts: false
toc:
  sidebar: left
---

## How does your phone straighten a slanted photo?

Photograph a page from an angle and a scanner app turns it into a flat, straight page in a second. The math behind that is a single $$3 \times 3$$ matrix called a **homography**, and it is the goal of this post.

This is **Part 1b** of _How a Camera Sees_, a series on Andreas Geiger's Computer Vision course at the University of Tübingen. [Part 1a]({% post_url 2026-12-03-points-lines-infinity %}) introduced homogeneous coordinates: add a 1 to every point, scale does not matter, and a last number of 0 means a point at infinity. Here we use that idea to **move shapes**: slide, rotate, resize, stretch and tilt them, each with one matrix multiplication.

## Five ways to move a square

Imagine a square drawn on paper. There are five ways to move it, from the simplest to the most powerful. Each one can do everything the one before it can, plus one new thing:

- **Translation:** slide it.
- **Euclidean:** slide it and turn it.
- **Similarity:** also make it bigger or smaller.
- **Affine:** also stretch and slant it, so it becomes a parallelogram.
- **Projective (homography):** turn it into any 4-sided shape, like a square photographed at an angle.

{% include figure.liquid loading="eager" path="assets/img/how-a-camera-sees/transformations.png" class="img-fluid rounded z-depth-1" zoomable=true caption="The dashed square is the original. Each step to the right can change more." %}

You will see the term **DoF (degrees of freedom)**. It just means _how many numbers you need to describe the move_. Sliding needs 2 (how far right, how far up). The most powerful one, the homography, needs 8.

## Step 1: Translation (sliding)

Sliding a point means adding a shift: $$\mathbf{x}' = \mathbf{x} + \mathbf{t}$$. Move the point $$(1, 1)$$ by 2 to the right and 3 up, and you get $$(3, 4)$$.

Rotating and resizing are matrix multiplications, and we would like sliding to be one too, so that every move works the same way. The extra 1 from Part 1a makes that possible:

$$
\bar{\mathbf{x}}' = \begin{bmatrix} \mathbf{I} & \mathbf{t} \\ \mathbf{0}^\top & 1 \end{bmatrix} \bar{\mathbf{x}}
\qquad\text{e.g.}\qquad
\begin{bmatrix} 1 & 0 & 2 \\ 0 & 1 & 3 \\ 0 & 0 & 1 \end{bmatrix}
\begin{pmatrix} 1 \\ 1 \\ 1 \end{pmatrix} =
\begin{pmatrix} 1 + 2 \\ 1 + 3 \\ 1 \end{pmatrix} =
\begin{pmatrix} 3 \\ 4 \\ 1 \end{pmatrix}
$$

The 1 at the bottom of the point multiplies the shift numbers (2 and 3), and that is how they get added on.

Now that every move is a matrix:

- **Two moves in a row** = multiply their two matrices into one.
- **Undoing a move** = use the inverse matrix. Here that slides back by $$(-2, -3)$$.

## Step 2: Euclidean (slide and turn) and similarity (resize)

Turning a point by an angle $$\theta$$ uses the **rotation matrix**:

$$
\mathbf{R} = \begin{bmatrix} \cos\theta & -\sin\theta \\ \sin\theta & \cos\theta \end{bmatrix}
\qquad
\bar{\mathbf{x}}' = \begin{bmatrix} \mathbf{R} & \mathbf{t} \\ \mathbf{0}^\top & 1 \end{bmatrix} \bar{\mathbf{x}}
$$

For a quarter turn ($$90^\circ$$), $$\cos = 0$$ and $$\sin = 1$$, so $$\mathbf{R}$$ turns the point $$(1, 0)$$ into $$(0, 1)$$. Then slide it by $$(2, 3)$$ and it lands at $$(2, 4)$$. Both steps fit in one matrix:

$$
\begin{bmatrix} 0 & -1 & 2 \\ 1 & 0 & 3 \\ 0 & 0 & 1 \end{bmatrix}
\begin{pmatrix} 1 \\ 0 \\ 1 \end{pmatrix} =
\begin{pmatrix} 2 \\ 4 \\ 1 \end{pmatrix}
$$

A Euclidean move never changes the size or the shape, only where it is and which way it faces, like sliding a book across a table. The lecture's conditions $$\mathbf{R}\mathbf{R}^\top = \mathbf{I}$$ and $$\det(\mathbf{R}) = 1$$ just say: no stretching and no mirroring. It has **3 DoF**: one angle and two shift numbers.

A **similarity** adds a zoom number $$s$$: $$\mathbf{x}' = s\mathbf{R}\mathbf{x} + \mathbf{t}$$. With $$s = 2$$ the shape doubles in size, but a square still stays a square. That makes **4 DoF**.

## Step 3: Affine (stretch and slant)

Now replace the rotation with **any** $$2 \times 2$$ matrix $$\mathbf{A}$$: $$\mathbf{x}' = \mathbf{A}\mathbf{x} + \mathbf{t}$$. Take a square with corners $$(0, 0)$$, $$(1, 0)$$, $$(1, 1)$$, $$(0, 1)$$ and this $$\mathbf{A}$$:

$$
\mathbf{A} = \begin{bmatrix} 1 & 0.5 \\ 0 & 1 \end{bmatrix}
\qquad\text{which means}\qquad x' = x + 0.5\,y, \quad y' = y
$$

The bottom corners stay put, while the top corners slide right: $$(1, 1)$$ moves to $$(1.5, 1)$$ and $$(0, 1)$$ to $$(0.5, 1)$$. The square becomes a **parallelogram**. Its sides are slanted, but opposite sides are **still parallel**.

$$\mathbf{A}$$ has 4 numbers and the slide has 2, so an affine move has $$4 + 2 =$$ **6 DoF**.

## Step 4: Projective, the homography (tilt)

In every move so far, the bottom row of the $$3 \times 3$$ matrix was $$(0, 0, 1)$$, so the point's last number stayed 1. A **homography** $$\tilde{\mathbf{H}}$$ lets the bottom row be anything:

$$
\tilde{\mathbf{x}}' = \tilde{\mathbf{H}} \, \tilde{\mathbf{x}}
$$

Now the last number changes, so at the end you must **divide by it**, as in Part 1a. Try this $$\tilde{\mathbf{H}}$$, where only the bottom row is new:

$$
\tilde{\mathbf{H}} = \begin{bmatrix} 1 & 0 & 0 \\ 0 & 1 & 0 \\ 0 & 0.5 & 1 \end{bmatrix}
\qquad\text{so}\qquad (x, y, 1) \;\rightarrow\; (x, \; y, \; 0.5\,y + 1)
$$

Apply it to the square, dividing by the last number each time:

- $$(0, 0)$$: last number 1, stays $$(0, 0)$$
- $$(1, 0)$$: last number 1, stays $$(1, 0)$$
- $$(1, 1)$$: last number 1.5, becomes $$(1/1.5, \; 1/1.5) = (0.67, 0.67)$$
- $$(0, 1)$$: last number 1.5, becomes $$(0, 0.67)$$

The bottom edge keeps its length, but the top edge **shrinks** to 0.67, and the two sides now **lean towards each other**. That is exactly how a floor tile looks when you photograph it at an angle: the far edge looks smaller. Parallel lines are no longer parallel, but **straight lines stay straight**.

**Why 8 DoF, not 9?** $$\tilde{\mathbf{H}}$$ has 9 numbers, but doubling the whole matrix doubles every result, and after dividing by the last number you get the same point. So one number is not really free: $$9 - 1 =$$ **8**.

## Moving lines: a surprise

Points move with $$\tilde{\mathbf{H}}$$. You might expect lines to move with $$\tilde{\mathbf{H}}$$ too, but they do not. Lines move with the **inverse transpose**:

$$
\underbrace{\tilde{\mathbf{x}}' = \tilde{\mathbf{H}} \, \tilde{\mathbf{x}}}_{\text{points}}
\qquad\qquad
\underbrace{\tilde{\mathbf{l}}' = \tilde{\mathbf{H}}^{-\top} \, \tilde{\mathbf{l}}}_{\text{lines}}
$$

Why? Remember from Part 1a that a line is really a **rule** that tests points. Let us move everything right by 2 and follow the line $$x = 1$$.

1. A moved point is $$x' = x + 2$$, so the original point was $$x = x' - 2$$. That is the **undo** of the move.
2. Put the undo into the old rule $$x - 1 = 0$$: $$(x' - 2) - 1 = 0$$, which is $$x' - 3 = 0$$.
3. So the line has moved to $$x = 3$$. Correct!

To move a rule, you plug in the _undo_ of the move. That undo is the inverse, $$\tilde{\mathbf{H}}^{-1}$$. The transpose is only bookkeeping, because a line sits on the left side of the test $$\tilde{\mathbf{l}}^\top \tilde{\mathbf{x}}$$. The lecture calls objects like lines **co-vectors** for this reason. The same example with matrices:

$$
\mathbf{H} = \begin{bmatrix} 1 & 0 & 2 \\ 0 & 1 & 0 \\ 0 & 0 & 1 \end{bmatrix}
\qquad
\mathbf{H}^{-\top} = \begin{bmatrix} 1 & 0 & 0 \\ 0 & 1 & 0 \\ -2 & 0 & 1 \end{bmatrix}
$$

$$
\mathbf{H}^{-\top} (1, 0, -1)^\top = (1, 0, -3)^\top \;\rightarrow\; x = 3 \;\; \text{(correct)}
\qquad
\mathbf{H} (1, 0, -1)^\top = (-1, 0, -1)^\top \;\rightarrow\; x = -1 \;\; \text{(wrong way)}
$$

{% include figure.liquid loading="lazy" path="assets/img/how-a-camera-sees/covector.png" class="img-fluid rounded z-depth-1" zoomable=true caption="Moving a line with H sends it the wrong way. The inverse transpose gets it right." %}

The same rule is used in 3D graphics to move surface normals. Get it wrong on a stretched object, and its lighting looks wrong.

## The same five moves in 3D

In 3D, points get a fourth number and the matrices become $$4 \times 4$$. The five moves are the same, they just need more numbers: translation 3, Euclidean 6, similarity 7, affine 12 and projective 15 DoF.

The Euclidean one matters most: a camera moving through the world is exactly a 3D rotation plus a slide. We will use that in Part 2.

## Finding a homography from four points

Back to the scanner app. How does it find $$\tilde{\mathbf{H}}$$? In three steps:

1. **Match points.** Find the same spots in both images, for example the 4 corners of the page in the photo and where they should go on a flat page.
2. **Turn each match into equations.** Since $$\tilde{\mathbf{x}}_i' = \tilde{\mathbf{H}}\tilde{\mathbf{x}}_i$$ only holds up to scale, the lecture uses a trick: two vectors that point the same way have a cross product of 0, so $$\tilde{\mathbf{x}}_i' \times \tilde{\mathbf{H}}\tilde{\mathbf{x}}_i = \mathbf{0}$$. Each matching pair gives **2 equations** about the 9 unknown numbers of $$\tilde{\mathbf{H}}$$.
3. **Solve.** Stack all equations into one matrix $$\mathbf{A}$$ and find the vector $$\tilde{\mathbf{h}}$$ (the 9 numbers of $$\tilde{\mathbf{H}}$$) that makes $$\mathbf{A}\tilde{\mathbf{h}}$$ as close to zero as possible, with length 1. A standard tool called **SVD** gives it: the last column of $$\mathbf{V}$$ in $$\mathbf{A} = \mathbf{U}\mathbf{D}\mathbf{V}^\top$$.

This recipe is called the **Direct Linear Transform (DLT)**. $$\tilde{\mathbf{H}}$$ has 8 DoF and each pair gives 2 equations, so you need **at least 4 matching points**: $$4 \times 2 = 8$$.

{% include figure.liquid loading="lazy" path="assets/img/how-a-camera-sees/homography.png" class="img-fluid rounded z-depth-1" zoomable=true caption="Four matching corners are enough to compute the homography that straightens the page." %}

In practice, one OpenCV call does all of this for you:

```python
import cv2
import numpy as np

src = np.float32([[120, 80], [510, 140], [480, 560], [90, 500]])  # corners in the photo
dst = np.float32([[0, 0], [400, 0], [400, 550], [0, 550]])         # where they should go
H, _ = cv2.findHomography(src, dst)
flat = cv2.warpPerspective(img, H, (400, 550))
```

### Where homographies are used

A homography works whenever the thing you photograph is **flat** (a page, a wall, a football pitch), or when the camera **only turns** without moving:

- **Panoramas:** turn on the spot while taking photos, and homographies line them up into one wide picture.
- **Scanner apps:** straighten a slanted page.
- **Sports TV:** draw the offside line onto the pitch.
- **Augmented reality:** place a picture onto a flat surface in a live video.

## Key ideas

1. **Every move is a matrix.** Thanks to the extra 1, even a shift is a matrix multiplication, so moves chain by multiplying and undo by inverting.
2. **Five steps of freedom.** Translation (2 DoF), Euclidean (3), similarity (4), affine (6) and projective (8), each keeping less than the one before.
3. **A homography keeps only straight lines.** It is a $$3 \times 3$$ matrix with 8 DoF, and you divide by the last number at the end.
4. **Lines move differently.** Points use $$\tilde{\mathbf{H}}$$, lines use $$\tilde{\mathbf{H}}^{-\top}$$.
5. **Four points are enough.** DLT turns 4 or more matching points into $$\tilde{\mathbf{H}}$$ with one SVD.

## What's next

[Part 2]({% post_url 2026-12-03-from-3d-world-to-2d-pixel %}) moves from shapes to cameras: how a pinhole forms an image, perspective versus orthographic projection, and the matrix $$\mathbf{P} = \mathbf{K}[\mathbf{R} \mid \mathbf{t}]$$ that turns any 3D point into a pixel.

## Credits and further reading

This post follows section 2.1 of Lecture 2, _Image Formation_, in Prof. Andreas Geiger's Computer Vision course at the University of Tübingen. The diagrams are my own.

- [Computer Vision course page, with slides and lecture notes](https://uni-tuebingen.de/fakultaeten/mathematisch-naturwissenschaftliche-fakultaet/fachbereiche/informatik/lehrstuehle/autonomous-vision/lectures/computer-vision/) (University of Tübingen)
- [Computer Vision – Lecture 2.1 (Image Formation: Primitives and Transformations)](https://www.youtube.com/watch?v=D4wpa-prk4I), the lecture video
- [Richard Szeliski, Computer Vision: Algorithms and Applications](http://szeliski.org/Book/), chapter 2.1
- [Hartley and Zisserman, Multiple View Geometry in Computer Vision](https://www.robots.ox.ac.uk/~vgg/hzbook/), chapter 4 for the DLT
