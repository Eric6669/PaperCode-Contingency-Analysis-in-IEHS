<p align="center">
# Contingency-Analysis-in-IEHS
</p>

<div align="center">
![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg) 
![MATLAB](https://img.shields.io/badge/MATLAB-2022b+-red.svg)
</div>

## Abstract
Intensified coupling between **electric power system (EPS)** and **district heating system (DHS)** increases the risk of cascading failure, necessitating the contingency analysis in **integrated electricity and heating systems (IEHS)**. <br>
However, current studies assume **steady hydraulics** and focus on the malfunctions caused by thermal fluctuations without justifying the simplification of hydraulics. <br>
Thus, this paper proposes a combined **hydraulic transients** and **thermal dynamics** modelling and simulation framework for IEHS contingencies, laying the basis for a more realistic electric-heating fault propagation analysis.

## Case

* 1 Case I

<div align="center">
    <img src="Case_Fig/CaseI.png" alt="Case I" width="339" height="234">
    <br>
    <em>Fig 1. 6-nodes DHS & 6-buses EPS</em>
</div>

* 2 Case II (DHS-69nods + EPS-19buses)

<div align="center">
    <img src="Case_Fig/CaseII.png" alt="Case II" width="550" height="300">
    <br>
    <em>Fig 2. 69-nodes DHS & 19-buses EPS</em>
</div>

* 3 Case III (DHS-228nodes + EPS-118buses)

<div align="center">
    <img src="Case_Fig/CaseIII.png" alt="Case II" width="600" height="800">
    <br>
    <em>Fig 2. 228-nodes DHS & 118-buses EPS</em>
</div>

### Architecture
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
├── test-service.js
└── tools
```

