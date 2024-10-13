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
        
        dT = [Ts(1:nloads)-To(1:nloads);Ts(nloads+1:nnodes-1)-Tr(nloads+1:nnodes-1)];
        m_node(1:nnodes-1,1) = (-Phi)./Cp./dT.*Pbase; 
        m = linsolve(full(Ah(1:nnodes-1,:)),m_node(1:nnodes-1));

        v = m./s/rho;
        % Update pipe&node mass flow
        m_node = Ah*m;
        for k = 1:npipes
            Pipe_m{k}(t+1) = m(k,1);
        end
        for k = 1:nnodes
            Node_m{k}(t+1) = m_node(k,1);
        end
