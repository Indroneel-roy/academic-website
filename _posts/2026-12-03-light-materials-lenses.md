---
layout: post
title: "Light, Materials and Lenses: What Decides a Pixel's Brightness"
date: 2026-12-03 20:20:00+0600
description: The rendering equation, diffuse and shiny surfaces, why cameras need lenses, the thin lens equation and depth of field. Part 3 of How a Camera Sees.
tags: computer-vision photography
categories: how-a-camera-sees
related_posts: false
toc:
  sidebar: left
---

## Why does the sea look like a mirror at sunset?

Look straight down into calm water and you see the bottom. Look across it at a low angle, at sunset, and it reflects the sky like a mirror. Same water, same light, a completely different picture. How bright a pixel is depends on the light, the material and the angle, and that is what this post is about.

This is **Part 3** of _How a Camera Sees_, a series on Andreas Geiger's Computer Vision course at the University of Tübingen. It covers section 2.3 of Lecture 2, _Photometric Image Formation_. [Part 2]({% post_url 2026-12-03-from-3d-world-to-2d-pixel %}) answered **where** a 3D point lands in the image. Now we ask: **how bright, and what colour,** is that pixel?

The post has two halves: how light bounces off things, and how a lens collects that light.

## Light bounces before it reaches the camera

Light starts at a source, such as the sun or a lamp. It hits objects and bounces off them, sometimes many times, or bends through glass and water. A small part of it finally enters the camera and sets each pixel's brightness and colour.

### The rendering equation

One equation describes how much light leaves a surface point $$\mathbf{p}$$ towards the camera, in viewing direction $$\mathbf{v}$$, for a wavelength (colour) $$\lambda$$:

$$
L_{\text{out}}(\mathbf{p}, \mathbf{v}, \lambda) = L_{\text{emit}}(\mathbf{p}, \mathbf{v}, \lambda)
+ \int_{\Omega} \text{BRDF}(\mathbf{p}, \mathbf{s}, \mathbf{v}, \lambda) \cdot L_{\text{in}}(\mathbf{p}, \mathbf{s}, \lambda) \cdot (-\mathbf{n}^\top \mathbf{s}) \, d\mathbf{s}
$$

It looks heavy, but it reads like a sentence: **light going to the camera = light the surface makes itself + the sum of all incoming light, weighted by the material and the angle.**

- $$L_{\text{emit}}$$ is light the surface **produces** itself. It is zero for everything except light sources and screens.
- $$\int_\Omega$$ means **add up** the light arriving from every direction $$\mathbf{s}$$ in the half-sphere above the surface.
- $$L_{\text{in}}$$ is **how much light** arrives from each direction.
- The **BRDF** (bidirectional reflectance distribution function) describes the **material**: how much light arriving from $$\mathbf{s}$$ is sent towards $$\mathbf{v}$$.
- $$-\mathbf{n}^\top \mathbf{s}$$ is the **angle factor**, where $$\mathbf{n}$$ is the surface normal. Light hitting at a slant spreads over a larger area, so it is dimmer, like evening sun compared with noon sun.

### Diffuse, shiny and mirror surfaces

Most materials mix two kinds of reflection:

{% include figure.liquid loading="eager" path="assets/img/how-a-camera-sees/reflection.png" class="img-fluid rounded z-depth-1" zoomable=true caption="Diffuse surfaces scatter light evenly, shiny surfaces send most of it one way, and a mirror sends all of it one way." %}

- **Diffuse** (matte) surfaces scatter light equally in all directions, so they look the same from any angle: paper, chalk, a painted wall. Diffuse reflection creates **shading**: parts facing the light are brighter, parts turned away are darker. That gentle change in brightness is how we see 3D shape.
- **Specular** (shiny) surfaces send most light in one direction, creating a **highlight** that moves when you move: plastic, a polished apple, car paint.
- A **mirror** is perfect specular reflection.

Real materials such as cloth, skin and brushed metal have complicated BRDFs, which can even change from point to point on the same object.

### The Fresnel effect

How much a surface reflects also depends on the **viewing angle**. Looking straight at a surface, you see mostly the material; looking at a low, grazing angle, you see mostly reflection. That is the sunset sea from the start of this post, and almost every material does it, even wood and plastic.

### Global illumination

If you only follow light that bounces **once** (light → object → camera), the result looks flat and fake. In reality light bounces **many times**: a red wall tints a white floor slightly red, and objects block light to cast shadows. Following all those bounces is called **global illumination**. It looks realistic but is much more expensive to compute.

## Why cameras need lenses

A pinhole camera has an unsolvable trade-off:

- A **big hole** lets in lots of light, but each point on the sensor receives light from many points of the scene, so the image is **blurry**.
- A **small hole** gives a sharp image, but very little light gets in. The picture is **dark**, a long exposure is needed and anything that moves smears into **motion blur**. Make the hole _extremely_ small, and light spreads out as it passes through (diffraction), which blurs the image again.

A **lens** solves this. It collects a lot of light through a large opening and still **focuses** it, so all rays from one 3D point land on one pixel. For most computer vision geometry, the pinhole model from Part 2 is still a good approximation. To understand focus, blur and lens flaws, though, we need to model the lens itself.

### The thin lens equation

The simplest model is the **thin lens**. It follows two rules:

1. A ray **parallel** to the lens axis bends and passes through the **focal point**.
2. A ray through the **centre** of the lens goes straight on.

{% include figure.liquid loading="lazy" path="assets/img/how-a-camera-sees/thin-lens.png" class="img-fluid rounded z-depth-1" zoomable=true caption="Two rays are enough to find where an object comes into focus. Similar triangles turn this picture into the thin lens equation." %}

Where those two rays meet, the image is sharp. Similar triangles in the picture give the **thin lens equation**:

$$
\frac{1}{z_s} + \frac{1}{z_c} = \frac{1}{f}
$$

Here $$z_c$$ is the distance from the lens to the object, $$z_s$$ the distance from the lens to the sharp image (where the sensor should be), and $$f$$ the focal length.

**Example.** A 50 mm lens photographs something 2 m (2,000 mm) away:

$$
\frac{1}{z_s} = \frac{1}{50} - \frac{1}{2000} = 0.0195 \quad\Rightarrow\quad z_s \approx 51.3 \text{ mm}
$$

The sensor must sit 51.3 mm behind the lens. **Focusing** a camera means moving the lens until this distance is right. For a very distant object ($$z_c \to \infty$$), $$1/z_c \to 0$$ and $$z_s = f$$: the lens behaves like a pinhole at distance $$f$$, which is why the pinhole model works so well.

The focal length itself depends on how curved the glass is, its radius $$R$$, and the type of glass, its refractive index $$n$$: $$f = \frac{R}{2(n - 1)}$$ for a simple symmetric lens.

### Depth of field

A lens can only focus **one distance** perfectly. A point at another distance does not land as a dot; its rays meet in front of or behind the sensor and spread into a small blur, the **circle of confusion**.

{% include figure.liquid loading="lazy" path="assets/img/how-a-camera-sees/depth-of-field.png" class="img-fluid rounded z-depth-1" zoomable=true caption="A smaller aperture makes the blur circle of out-of-focus points smaller, so more of the scene looks sharp." %}

The **aperture**, the adjustable opening in the lens, controls how big that blur gets:

- A **big aperture** lets in lots of light but makes big blur circles, so only a thin slice of the scene is sharp. This is the blurry background of portrait photos.
- A **small aperture** makes small blur circles, so much more is sharp, but less light gets in and the image becomes darker or noisier.

Photographers describe the aperture with the **f-number**, the focal length divided by the aperture diameter:

$$
N = \frac{f}{d}
$$

It is written f/1.4, f/4, f/22 and so on. A **bigger number means a smaller hole**. The range of distances that look acceptably sharp is the **depth of field**. In the lecture's example photos, it grows from 0.8 cm at f/1.4 to 2.2 cm at f/4 and 12.4 cm at f/22.

## When lenses are not perfect

Two common lens flaws show up in almost every camera.

**Chromatic aberration.** Glass bends different colours by slightly different amounts, the same reason a prism makes a rainbow. Red, green and blue then focus at slightly different distances, which leaves **coloured fringes** along sharp edges. Good lenses reduce this with **compound lenses**: several pieces of different glass whose errors cancel out.

**Vignetting.** The **corners** of a photo are darker than the centre. Partly this is natural, because light reaching the edges arrives at a slant; partly it is mechanical, because the lens barrel blocks some rays to the edges. Since it is the same in every photo, it can be **calibrated** and removed: measure how much darker each pixel is, then brighten it back.

## Key ideas

1. **Brightness = light × material × angle.** The rendering equation adds up all incoming light, weighted by the BRDF and the angle factor.
2. **Materials reflect differently.** Diffuse surfaces give shading, shiny ones give highlights, and every material reflects more at grazing angles (Fresnel).
3. **Lenses beat pinholes.** A lens collects much more light and still focuses it.
4. **One distance is sharp.** The thin lens equation $$1/z_s + 1/z_c = 1/f$$ says where; the aperture and f-number decide how much around it also looks sharp.
5. **Real lenses have flaws.** Chromatic aberration gives colour fringes, vignetting gives dark corners, and both can be reduced or corrected.

## What's next

[Part 4]({% post_url 2026-12-03-inside-your-phones-camera %}) goes inside the camera body: the shutter, the sensor, the colour filter that lets a pixel see colour, gamma, and how a JPEG is made.

## Credits and further reading

This post follows section 2.3 of Lecture 2, _Image Formation_, in Prof. Andreas Geiger's Computer Vision course at the University of Tübingen. The diagrams are my own.

- [Computer Vision course page, with slides and lecture notes](https://uni-tuebingen.de/fakultaeten/mathematisch-naturwissenschaftliche-fakultaet/fachbereiche/informatik/lehrstuehle/autonomous-vision/lectures/computer-vision/) (University of Tübingen)
- [Richard Szeliski, Computer Vision: Algorithms and Applications](http://szeliski.org/Book/), chapter 2.2 on photometric image formation
