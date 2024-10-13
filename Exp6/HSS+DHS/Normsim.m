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
        %% HSS
        dT = Pipe_Ts(1:nloads)-Pipe_Tr(1:nloads);      
        mfeedback = sign(m);
        % update Ah,Bh,m
        Ah = Ah.*repmat(mfeedback',nnodes,1);
        Bh = Bh.*mfeedback';
        m = abs(m);
        m_node = Ah*m;
        
        
        
        
        
        Kf = 0.02*ones(npipes,1);


