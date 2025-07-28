# Contingency-Analysis-in-IEHS

<div align="center">

![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg) 
![MATLAB](https://img.shields.io/badge/MATLAB-2022b+-red.svg)

</div>

## Abstract

<p align="center">
  <img src="https://img.shields.io/badge/Electric_Power_System-✓-blue" alt="EPS">
  <img src="https://img.shields.io/badge/District_Heating_System-✓-orange" alt="DHS">
  <img src="https://img.shields.io/badge/Integrated_Electricity_and_Heating_Systems-✓-critical" alt="IEHS">
</p>

The intensified coupling between **Electric Power Systems (EPS)** and **District Heating Systems (DHS)** significantly elevates cascading failure risks, demanding comprehensive contingency analysis in **Integrated Electricity and Heating Systems (IEHS)**.
However, current studies assume steady hydraulics and focus on the malfunctions caused by thermal fluctuations without justifying the simplification of hydraulics. Thus, this paper proposes a combined hydraulic transients and thermal dynamics modelling and simulation framework for IEHS contingencies.

**Our Contribution:**  
✅ **Hydraulic Transients** + **Thermal Dynamics** unified framework <br>
✅ Detailed model of **Leakage Faults** <br>
✅ An **electrical-hydraulic-thermal** contingency simulation algorithm <br>


## Case Studies

The topologies of IEHS in Case I-II are shown in Fig.1 and Fig.2. <br>
The DHS of Case III is shown in Fig.3. <br>
The detailed information can be found in [Hydraulic-Transients-and-Thermal-Dynamics-Embedded-Contingency-Analysis-of-IEHS](https://github.com/Eric6669/Hydraulic-Transients-and-Thermal-Dynamics-Embedded-Contingency-Analysis-of-IEHS)

* 1. Case I

<div align="center">
    <img src="Case_Fig/CaseI.png" alt="Case I" width="350" height="250">
    <br>
    <em>Fig 1. 6-nodes DHS & 6-buses EPS</em>
</div>

* 2. Case II

<div align="center">
    <img src="Case_Fig/CaseII.png" alt="Case II" width="500" height="300">
    <br>
    <em>Fig 2. 69-nodes DHS & 19-buses EPS</em>
</div>

* 3. Case III

<div align="center">
    <img src="Case_Fig/CaseIII.png" alt="Case II" width="500" height="700">
    <br>
    <em>Fig 3. 228-nodes DHS & 118-buses EPS</em>
</div>

## Architecture

```
Code
├── LICENSE
├── .gitattributes
├── README.md
├── Case_Fig
│   ├── CaseI.png
│   ├── CaseII.png                      
│   └── CaseIII.png            
├── Case I   
│   ├── HTS
│   ├── IEHS+HSS                  
│   └── IEHS+HTS
├── Case II
│   ├── HSS
│   ├── HTS                  
│   └── IEHS+HTS
├── Case III 
│   ├── HSS
│   ├── IEHS+HSS                  
│   └── IEHS+HTS            
├── Case III 
│   ├── HSS
│   ├── IEHS+HSS                  
│   └── IEHS+HTS  
├── are.m
└── minmax_normalize.m
```

Loading...