% /*
%  * @Descripttion: 
%  * @version: 
%  * @Author: Ke Wang
%  * @Date: 2024-10-13 16:02:38
%  * @LastEditors: Ke Wang
%  * @LastEditTime: 2024-10-13 16:02:52
%  */

clear;clc;close all;
DHSdata;Init_data;

for t = 1:N
    %% HSS + DHS
    thermal_err = 1;
    hydraulic_err = 1;
    while hydraulic_err>1e-3||thermal_err>1e-3
     


