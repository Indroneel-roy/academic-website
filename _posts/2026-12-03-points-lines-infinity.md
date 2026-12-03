---
layout: post
title: "Points, Lines and Infinity: The Math Language of Computer Vision"
date: 2026-12-03 10:00:00+0600
description: Homogeneous coordinates explained simply, from parallel lines that meet to points at infinity. Part 1a of How a Camera Sees.
tags: computer-vision math
categories: how-a-camera-sees
related_posts: false
toc:
  sidebar: left
---

## Why parallel lines meet in every photo

Stand between the rails of a straight railway track and look ahead. The rails are parallel, yet in every photo they meet at a single point on the horizon. To describe that, computer vision needs a kind of math in which parallel lines are allowed to meet.

{% include figure.liquid loading="eager" path="assets/img/how-a-camera-sees/railway.png" class="img-fluid rounded z-depth-1" zoomable=true caption="The rails never meet in the real world, yet in the picture they meet at the vanishing point." %}

This is **Part 1a** of _How a Camera Sees_, a series on Andreas Geiger's Computer Vision course at the University of Tübingen. It covers section 2.1 of Lecture 2: points, lines, planes, curves and **points at infinity**. You only need vectors, dot products and matrix multiplication.

## Why ordinary coordinates are not enough

Ordinary $$(x, y)$$ coordinates struggle with three things a camera does. Shifting a point is an addition while rotating it is a multiplication, so they do not combine into one matrix. Parallel lines need a special case, because they never meet. And perspective is a division by distance.

One trick fixes all three: **add one extra number to every point**. This is called _homogeneous coordinates_, and every camera model in computer vision is written in it.

## Homogeneous coordinates

An ordinary 2D point $$\mathbf{x} = (x, y)$$ gets a third number:

$$
\tilde{\mathbf{x}} = (\tilde{x}, \tilde{y}, \tilde{w}) \in \mathbb{P}^2 = \mathbb{R}^3 \setminus \{(0, 0, 0)\}
$$

**Scale does not matter.** $$(3, 5, 1)$$, $$(6, 10, 2)$$ and $$(30, 50, 10)$$ are all the same point. Picture each one as an arrow from the origin: they all lie on one line, and the 2D point is where that line crosses the plane $$w = 1$$.

{% include figure.liquid loading="lazy" path="assets/img/how-a-camera-sees/rays.png" class="img-fluid rounded z-depth-1" zoomable=true caption="Scaling a homogeneous vector slides it along a line through the origin. Where that line pierces the plane w = 1 is the 2D point." %}

- **Going in:** add a 1 at the end. $$(3, 5)$$ becomes the _augmented vector_ $$\bar{\mathbf{x}} = (3, 5, 1)$$.
- **Going out:** divide by the last number.

$$
\bar{\mathbf{x}} = \frac{\tilde{\mathbf{x}}}{\tilde{w}} = \left(\frac{\tilde{x}}{\tilde{w}}, \frac{\tilde{y}}{\tilde{w}}, 1\right)
\qquad \text{e.g.} \quad (6, 10, 2) \rightarrow (3, 5, 1) \rightarrow (3, 5)
$$

### Points at infinity

If the last number is **0**, you cannot divide by it. These are **points at infinity**: $$(\tilde{x}, \tilde{y}, 0)$$ means "infinitely far away in the direction $$(\tilde{x}, \tilde{y})$$". Watch $$(1, 0, \tilde{w})$$ as $$\tilde{w}$$ shrinks:

$$
(1, 0, 1) \rightarrow (1, 0) \qquad (1, 0, 0.1) \rightarrow (10, 0) \qquad (1, 0, 0.001) \rightarrow (1000, 0)
$$

The point runs off to infinity along the x-axis. Ordinary coordinates cannot write such a point down. Homogeneous coordinates can, and that is what lets parallel lines meet.

## Lines are three numbers too

A 2D line is $$\tilde{\mathbf{l}} = (a, b, c)$$, and a point lies on it when

$$
\tilde{\mathbf{l}}^\top \bar{\mathbf{x}} = a x + b y + c = 0
$$

So a line is a _test_: feed it a point, and it answers 0 if the point is on it. For example, $$x = 1$$ is $$(1, 0, -1)$$. The point $$(1, 5)$$ gives $$1 + 0 - 1 = 0$$, so it is on the line; $$(3, 5)$$ gives $$2$$, so it is not.

Notice that points and lines are _both_ three numbers. This symmetry, called **point–line duality**, means every rule for points has a twin rule for lines.

If you divide $$\tilde{\mathbf{l}}$$ so that $$(a, b)$$ has length 1, you get the **normalized form** $$\tilde{\mathbf{l}} = (\mathbf{n}, -d)$$: $$\mathbf{n}$$ is the **normal**, pointing straight out of the line, and $$d$$ is the line's **distance from the origin**.

## The cross product does the work

The cross product of two 3-vectors is perpendicular to both of them. That single property gives two rules:

$$
\underbrace{\tilde{\mathbf{x}} = \tilde{\mathbf{l}}_1 \times \tilde{\mathbf{l}}_2}_{\text{where two lines meet}}
\qquad\qquad
\underbrace{\tilde{\mathbf{l}} = \bar{\mathbf{x}}_1 \times \bar{\mathbf{x}}_2}_{\text{line through two points}}
$$

Why does the first one work? $$\tilde{\mathbf{l}}_1 \times \tilde{\mathbf{l}}_2$$ is perpendicular to $$\tilde{\mathbf{l}}_1$$, so $$\tilde{\mathbf{l}}_1^\top \tilde{\mathbf{x}} = 0$$ and the point lies on line 1. For the same reason it lies on line 2. The lecture writes the cross product as a matrix times a vector, $$\mathbf{a} \times \mathbf{b} = [\mathbf{a}]_\times \mathbf{b}$$:

$$
[\mathbf{a}]_\times = \begin{bmatrix} 0 & -a_3 & a_2 \\ a_3 & 0 & -a_1 \\ -a_2 & a_1 & 0 \end{bmatrix}
$$

**Two lines that cross.** $$y = 1$$ is $$(0, 1, -1)$$ and $$x = 2$$ is $$(1, 0, -2)$$:

$$
(0, 1, -1) \times (1, 0, -2) = (-2, -1, -1) \sim (2, 1, 1) \;\rightarrow\; \text{the point } (2, 1)
$$

The $$\sim$$ means "is the same point as": multiplying by $$-1$$ is just a change of scale.

**Two parallel lines.** $$x = 1$$ is $$(1, 0, -1)$$ and $$x = 2$$ is $$(1, 0, -2)$$:

$$
(1, 0, -1) \times (1, 0, -2) = (0, 1, 0)
$$

The last number is 0, so this is a point at infinity in the direction $$(0, 1)$$, straight up, which is exactly the direction both lines run. **Parallel lines meet at infinity.** A camera maps that point to an ordinary point in the photo: the vanishing point of our railway track.

{% include figure.liquid loading="lazy" path="assets/img/how-a-camera-sees/intersections.png" class="img-fluid rounded z-depth-1" zoomable=true caption="Crossing lines give an ordinary point. Parallel lines give a point at infinity in their shared direction." %}

So one formula covers every case: if the last number is 0, the lines are parallel.

## The line at infinity

All points at infinity lie on one line, $$\tilde{\mathbf{l}}_\infty = (0, 0, 1)$$, because

$$
(0, 0, 1) \cdot (\tilde{x}, \tilde{y}, 0) = 0 \quad \text{for every } \tilde{x}, \tilde{y}
$$

Its equation is simply $$\tilde{w} = 0$$. In a photo of flat land, the horizon is the image of the ground's line at infinity.

## Curves: conics

Slice a double cone (two ice-cream cones touching at their tips) with a flat plane, and you get a **conic**. A flat cut gives a circle, a slight tilt an ellipse, a tilt as steep as the cone's side a parabola, and a steeper cut through both cones a hyperbola. Every one of them fits a single equation with a symmetric $$3 \times 3$$ matrix $$\mathbf{Q}$$:

$$
\{ \bar{\mathbf{x}} \mid \bar{\mathbf{x}}^\top \mathbf{Q} \, \bar{\mathbf{x}} = 0 \}
$$

A line uses $$\bar{\mathbf{x}}$$ once, so its equation is linear; a conic uses it twice, so its equation is quadratic. For example, the unit circle $$x^2 + y^2 - 1 = 0$$ is

$$
\begin{pmatrix} x & y & 1 \end{pmatrix}
\begin{bmatrix} 1 & 0 & 0 \\ 0 & 1 & 0 \\ 0 & 0 & -1 \end{bmatrix}
\begin{pmatrix} x \\ y \\ 1 \end{pmatrix} = x^2 + y^2 - 1 = 0
$$

Why does a camera care? A round coin photographed at an angle shows up as an ellipse. Because a conic is just a matrix, you can compute exactly how it changes between views, which is useful for camera calibration and multi-view geometry.

## Going 3D

Everything carries over to 3D with one more number.

- **Points:** $$\tilde{\mathbf{x}} = (\tilde{x}, \tilde{y}, \tilde{z}, \tilde{w})$$. Divide by $$\tilde{w}$$ to get back, and $$\tilde{w} = 0$$ is a point at infinity. $$(2, 4, 6, 2)$$ is the point $$(1, 2, 3)$$.
- **Planes** play the role of lines: $$\tilde{\mathbf{m}} = (a, b, c, d)$$, and a point is on the plane when $$ax + by + cz + d = 0$$. A floor at height 3, $$z - 3 = 0$$, is $$(0, 0, 1, -3)$$. In normalized form $$(\mathbf{n}, -d)$$, $$\mathbf{n}$$ is the plane's normal and $$d$$ its distance from the origin, so the equation reads $$\mathbf{n} \cdot \mathbf{x} = d$$.
- **The plane at infinity** is $$\tilde{\mathbf{m}}_\infty = (0, 0, 0, 1)$$. Its equation is simply $$\tilde{w} = 0$$.
- **3D lines** are the awkward ones. Writing a line through two points as $$\mathbf{x} = (1 - \lambda)\mathbf{p} + \lambda \mathbf{q}$$ uses 6 numbers, but a 3D line has only 4 degrees of freedom. Leaner options are the two-plane parameterization and Plücker coordinates.
- **Quadrics** are 3D conics: $$\bar{\mathbf{x}}^\top \mathbf{Q} \, \bar{\mathbf{x}} = 0$$ with a $$4 \times 4$$ matrix $$\mathbf{Q}$$ gives spheres, ellipsoids, paraboloids, hyperboloids and saddles.

The lecture ends this topic with research from Geiger's own group: [Superquadrics Revisited](https://arxiv.org/abs/1904.09970) (Paschalidou, Ulusoy and Geiger, CVPR 2019). It extends quadrics so that a neural network can describe objects such as chairs and airplanes with a handful of simple parts.

## Key ideas

1. **Add one number.** A homogeneous point is an ordinary point with an extra coordinate, usually 1.
2. **Scale does not matter.** $$(3, 5, 1)$$ and $$(6, 10, 2)$$ are the same point. Divide by the last number to get back.
3. **$$\tilde{w} = 0$$ means infinity.** A point with last number 0 is a direction, not a place.
4. **The cross product does the work.** Meeting point of two lines: $$\tilde{\mathbf{l}}_1 \times \tilde{\mathbf{l}}_2$$. Line through two points: $$\bar{\mathbf{x}}_1 \times \bar{\mathbf{x}}_2$$. Parallel lines simply give a point at infinity.
5. **3D is the same story.** Points and planes get a fourth number, and conics become quadrics. Only 3D lines are awkward.

## What's next

In **[Part 1b]({% post_url 2026-12-03-moving-shapes-homography %})** we learn to move these shapes: translation, rotation, scaling, affine maps and the homography behind panorama stitching and document-scanner apps.

## Credits and further reading

This post follows section 2.1 of Lecture 2, _Image Formation_, in Prof. Andreas Geiger's Computer Vision course at the University of Tübingen. The diagrams are my own.

- [Computer Vision course page, with slides, lecture notes and exercises](https://uni-tuebingen.de/fakultaeten/mathematisch-naturwissenschaftliche-fakultaet/fachbereiche/informatik/lehrstuehle/autonomous-vision/lectures/computer-vision/) (University of Tübingen)
- [Computer Vision – Lecture 2.1 (Image Formation: Primitives and Transformations)](https://www.youtube.com/watch?v=D4wpa-prk4I), the lecture video
- [Richard Szeliski, Computer Vision: Algorithms and Applications](http://szeliski.org/Book/), chapter 2.1, free online
- [Hartley and Zisserman, Multiple View Geometry in Computer Vision](https://www.robots.ox.ac.uk/~vgg/hzbook/), chapter 2
