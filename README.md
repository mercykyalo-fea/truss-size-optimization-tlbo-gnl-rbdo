Structural Size Optimization of Trusses: Linear, Geometrically Nonlinear (GNL), and Reliability-Based Design Optimization (RBDO)

Author: Mercy Mueke Kyalo
Affiliation: Department of Structural and Geotechnical Engineering, Széchenyi István University, Győr, Hungary
Academic Advisor: Dr. Muayad Habashneh

Thesis Document

Final B.Sc. Thesis(2026).pdf — Size Optimization of Steel Trusses with Verification in AXISVM (Széchenyi István University, 2026)

Overview

This repository contains custom MATLAB finite element and metaheuristic optimization frameworks developed to minimize the structural weight of planar and spatial trusses while satisfying Ultimate Limit State (ULS) stress, Serviceability Limit State (SLS) displacement, and probabilistic reliability constraints.

The codebase progresses across three stages:

1. Linear Elastic FEM + Teaching–Learning-Based Optimization (TLBO): Custom 2D/3D stiffness matrix assembly and constraint-penalized TLBO sizing, independently verified in AxisVM and benchmarked against published ANSYS literature.

2. Elastic Geometrically Nonlinear (GNL) Analysis + TLBO: A 3D corotational truss finite element solver using incremental Newton–Raphson equilibrium and tangent stiffness updating to capture large-displacement geometry effects.

3. Reliability-Based Design Optimization (RBDO): A stochastic optimization framework coupling the GNL solver and modified TLBO operators (Teaching_RBDO.m, Learning_RBDO.m, Specifier_RBDO.m) with Monte Carlo Simulation (MCS) to enforce target reliability indices (\(\beta \geq \beta_T\)) under material and load uncertainties.

Repository Structure


 01_10Bar_Linear_TLBO/ — Custom 2D linear truss FEM solvers, discrete area generators, quadratic penalty functions, and TLBO optimization routines for the 10-bar planar truss benchmark.

 02_25Bar_Linear_TLBO/ — Custom 3D spatial truss FEM solvers and TLBO size optimization scripts for the 25-bar space truss benchmark across 8 design variable groups.

 03_Elastic_GNL_Extension/ — 3D corotational truss element formulation, incremental Newton–Raphson equilibrium solver, and deterministic GNL-TLBO optimization scripts.

•RBDO/ — Probabilistic optimization modules incorporating random variables (Young's modulus E, applied loads P, cross-sectional areas A) and Monte Carlo failure probability (\(P_{f}\)) / reliability index (β) tracking.

Requirements & Usage


Software: MATLAB (R2022b or newer recommended; no external toolboxes required for core FEM/TLBO scripts).

Verification Environment: AxisVM X7/X8 (used for independent finite element validation of optimized cross-sections).

Extended Study Summary: Geometrically Nonlinear (GNL) & Reliability-Based Design Optimization (RBDO)

This research extends a previously developed Teaching–Learning-Based Optimization (TLBO) framework for minimizing the weight of steel truss structures while satisfying ultimate and serviceability limit state requirements. The baseline study established a MATLAB-based optimization workflow validated on standard 10-bar planar and 25-bar spatial truss benchmarks, with optimized designs independently verified in AxisVM to evaluate stress and displacement responses before and after size optimization.

Building on that linear foundation, the extended framework improves the representation of real-world structural behavior by introducing elastic geometrically nonlinear (GNL) analysis and reliability-based design optimization (RBDO):

• Elastic Geometrically Nonlinear (GNL) Formulation: Unlike linear elastic analysis, elastic GNL analysis accounts for changes in structural geometry and deformed equilibrium under load while keeping the material within its elastic range (excluding materially and geometrically nonlinear plastic analysis due to its high iterative computational cost).

• Reliability-Based Design Optimization (RBDO): To account for real-world uncertainties in structural properties and applied loads, parameters such as Young's modulus (E), external loads (P), and cross-sectional areas ((A) are modeled as random variables with specified probability distributions. Structural safety is evaluated via Monte Carlo Simulation (MCS) using failure probability (P{f}) and reliability index (beta) metrics against target safety thresholds.

By coupling elastic GNL analysis and probabilistic reliability assessment directly with the TLBO algorithm, the framework identifies lightweight truss designs that satisfy both deterministic performance and stochastic safety criteria—and is currently being extended to a 72-bar spatial truss to evaluate scalability on more complex three-dimensional structures.
