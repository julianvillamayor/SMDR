# SMDR 

MLD Defect Inspection Microscopy Technique

Author: Julian Villamayor

CSU-ERC / FIUBA


This repository contains resources developed for the construction of a microscopy system for inspecting defects in Multilayer dielectric coatings. This system is called SMDR (_Sistema de Microscopia de Defectos por Reflexion_, as it stands in spanish).

The built device consists of a mechanical stage, based upon an open source 3D printer. Then on top of it is mounted a microscopy device based on the Olympus BX53 reflection microscope, with a camera for taking pictures.

![SMDR render](assembly.png) Render from the SMDR

The SMDR scans MLD surfaces that are being projected a periodic or random light pattern, taking pictures at each point with a given magnification and then assembling the individual tiles into a big image, following the light pattern. The device has the possibility of measuring optics up to 4 inches, and can be used with either a projector or a LED screen as illumination source for the pattern. 

![3in](image3Pulgadas.png) 3in optic scanned with the SMDR. It has ca. 1200 stitched tiles.

---

This repository contains the following folders:

* `\CAD`: Contains 3D models (.STEP files) for the whole SMDR assembly and assorted designed parts relevant for operation.

* `\code`: MATLAB Codes for the following tasks: 
    -   Device communication, microscope movement and scan coordination
    -   Image reconstruction
    -   Region of Interest selection
    -   Defect statistics processing and defect count

* `\config`: Configuration files for the CB2 MCU. The firmware for running the SMDR is Klipper and the relevant motor config and calibration is provided for the developed prototype.

* `\manuals`: Instructions for operation of the device.

* `\thesis`: The SMDR corresponds to the experimental work required for my Licenciatura degree at University of Buenos Aires. This thesis narrates the construction and characterization of the device.