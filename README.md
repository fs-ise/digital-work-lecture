<p align="center">
    <img alt="Lecture Logo" src="https://raw.githubusercontent.com/fs-ise/digital-work-lecture/main/assets/images/IDW-logo.png" width="600px">
</p>

<div align="center">

[![Offered by FS/ISE](https://img.shields.io/badge/Offered%20by-FS%2FISE-blue)](https://fs-ise.github.io/handbook/)
[![Spelling Check](https://github.com/fs-ise/digital-work-lecture/actions/workflows/spelling.yml/badge.svg)](https://github.com/fs-ise/digital-work-lecture/actions/workflows/spelling.yml)
![Links Fix](https://github.com/fs-ise/digital-work-lecture/actions/workflows/links_fix.yml/badge.svg)
![Documentation Status](https://img.shields.io/github/actions/workflow/status/fs-ise/digital-work-lecture/pages.yml?label=documentation)
![License: CC BY 4.0](https://img.shields.io/badge/License-CC%20BY%204.0-green.svg)
[![DOI](https://zenodo.org/badge/747736072.svg)](https://doi.org/10.5281/zenodo.13893041)

</div>

# The Digital Work Lecture

Welcome! The Digital Work Lecture is organized by the digital work lab (Prof. Dr. Gerit Wagner) at Otto-Friedrich-Universität Bamberg.
You can find more information on the following pages:

- [Lecture page](https://fs-ise.github.io/digital-work-lecture/)
- [Syllabus](https://fs-ise.github.io/digital-work-lecture/syllabus.html)
- [Teaching notes](https://fs-ise.github.io/digital-work-lecture/teaching_notes.html)

## Building the materials

The website and slides are built with [Quarto](https://quarto.org/).
Course metadata and the session overview are maintained in `course.yml`.

```sh
pip install -r requirements.txt

# Preview the website and slides
quarto preview

# Render the website to _site/
make site

# Render the website and slide PDFs (requires Docker)
make all

# Render a single slide deck as PDF
make _site/slides/01-drivers-of-change.pdf
```

Slides are in `slides/`, teaching notes in `notes/`, and exercises in `exercises/`.

## Citation

Wagner, G., (2024). The Digital Work Lecture. Zenodo. https://doi.org/10.5281/zenodo.13893041

## License

The contents are licensed under the [CC-BY 4.0 License](https://creativecommons.org/licenses/by/4.0/).
