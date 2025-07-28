# Contingency-Analysis-in-IEHS

<div align="center">

![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg) 
![MATLAB](https://img.shields.io/badge/MATLAB-2022b+-red.svg)
![MATLAB](https://img.shields.io/badge/any_text-you_like-blue)

</div>

### Abstract

Intensified coupling between **electricity and heating systems** increases the risk of cascading failure, necessitating the contingency analysis in **integrated electricity and heating systems (IEHS)**. <br>
However, current studies assume *steady hydraulics* and focus on the malfunctions caused by thermal fluctuations without justifying the simplification of hydraulics. Thus, this paper proposes a combined *hydraulic transients* and *thermal dynamics* modelling and simulation framework for IEHS contingencies, laying the basis for a more realistic electric-heating fault propagation analysis.

### Case

* 1 Case I ()

![这是图片](/assets/img/philly-magic-garden.jpg "Magic Gardens")

* 2 Case II ()

![这是图片](/assets/img/philly-magic-garden.jpg "Magic Gardens")

* 3 Case III ()

![这是图片](/assets/img/philly-magic-garden.jpg "Magic Gardens")

### Architecture
```
Code
├── Readme.md
├── app
├── config
│   ├── default.json
│   ├── dev.json                // 开发环境
│   ├── experiment.json         // 实验
│   └── test.json
├── data
├── doc                         // 文档
├── environment
├── gulpfile.js
├── locales
├── logger-service.js           // 启动日志配置
├── node_modules
├── package.json
├── app-service.js              // 启动应用配置
├── static                      // web静态资源加载
│   └── initjson
│       └── config.js         // 提供给前端的配置
├── test
├── test-service.js
└── tools
```

