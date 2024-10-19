% /*
%  * @Descripttion: 
%  * @version: 
%  * @Author: Ke Wang
%  * @Date: 2024-10-11 15:11:59
%  * @LastEditors: Ke Wang
%  * @LastEditTime: 2024-10-11 15:12:06
%  */
tau = 0.5;
tsim = 3600*6; % total simulation time 6h
N = tsim/tau; % 1<=t<=N  N=120
h = 500; % dx = 250m
M = round(len./h); % 1<=x<=M
N_piece = 0;
for k =1:npipes
    N_piece = N_piece + M(k);
end

%% Variables
Pipe_Ts = cell(npipes,1);
Pipe_Tr = cell(npipes,1);
Node_Ts = cell(nnodes,1);
Node_Tr = cell(nnodes,1);
for k = 1:npipes
    Pipe_Ts{k} = 80*ones(M(k)+1,N+1);
    Pipe_Tr{k} = 40*ones(M(k)+1,N+1);
end
for k = 1:nnodes
    Node_Ts{k} = 80*ones(N+1,1);
    Node_Tr{k} = 40*ones(N+1,1);
end
Node_Ta = 0;
Pipe_M = 20*ones(npipes,N+1);
Pipe_H = 100*ones(npipes,N+1);
Node_M = 20*ones(nnodes,N+1);
Node_M(ids_connect,:) = 0;
Node_H = 100*ones(nnodes,N+1);
Node_Phi = 20*ones(nnodes,N+1);
Node_Phi(ids_connect,:) = 0;

Pipe_Ts_pred = cell(npipes,1);
Pipe_Tr_pred = cell(npipes,1);
Pipe_Ts_corr = cell(npipes,1);
Pipe_Tr_corr = cell(npipes,1);
for k = 1:npipes
    Pipe_Ts_pred{k} = zeros(M(k)+1,N+1);
    Pipe_Tr_pred{k} = zeros(M(k)+1,N+1);
    Pipe_Ts_corr{k} = zeros(M(k)+1,N+1);
    Pipe_Tr_corr{k} = zeros(M(k)+1,N+1);
end

Set_Phind = readtable('MySet.xlsx','Sheet','Set_Phind');
Set_Tsnd = readtable('MySet.xlsx','Sheet','Set_Tsnd');
Set_Trnd = readtable('MySet.xlsx','Sheet','Set_Trnd');
Set_Hnd = readtable('MySet.xlsx','Sheet','Set_Hnd');
Set_Phind = table2array(Set_Phind);
Set_Tsnd = table2array(Set_Tsnd);
Set_Trnd = table2array(Set_Trnd);
Set_Hnd = table2array(Set_Hnd);