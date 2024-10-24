% /*
%  * @Descripttion: 
%  * @version: 
%  * @Author: Ke Wang
%  * @Date: 2024-10-19 13:31:22
%  * @LastEditors: Ke Wang
%  * @LastEditTime: 2024-10-19 13:31:29
%  */
a = 1000;
tau = 0.5; tau_thermal = 6*60;
tsim = 3600*6; % total simulation time 6h
N = tsim/tau; % 1<=t<=N  N=120
h = 500; % dx = 250m
M = round(len./h); % 1<=x<=M
N_piece = 0;
for k =1:npipes
    N_piece = N_piece + M(k);
end
filepath = 'Exp6\HTS+DHS\a_1000-x_500-t_0_5';
InitHn = load(fullfile(filepath, 'InitHn.mat'));
InitMn = load(fullfile(filepath, 'InitMn.mat'));
InitPhin = load(fullfile(filepath, 'InitPhin.mat'));
InitTsn = load(fullfile(filepath, 'InitTsn.mat'));
InitTrn = load(fullfile(filepath, 'InitTrn.mat'));

%% Variables
Pipe_Ts = cell(npipes,1);
Pipe_Tr = cell(npipes,1);
Pipe_M = cell(npipes,1);
Pipe_H = cell(npipes,1);
Node_Ts = cell(nnodes,1);
Node_Tr = cell(nnodes,1);
for k = 1:npipes
    Pipe_Ts{k} = 80*ones(M(k)+1,N+1);
    Pipe_Tr{k} = 40*ones(M(k)+1,N+1);
    Pipe_M{k} = 100*ones(M(k)+1,N+1);
    Pipe_H{k} = 1000*ones(M(k)+1,N+1);
end
for k = 1:nnodes
    Node_Ts{k} = InitTsn.Node_Ts{k};
    Node_Tr{k} = InitTrn.Node_Tr{k};
end
Node_Ta = 0;

Node_M = InitMn.Node_M;
Node_H = InitHn.Node_H;
Node_Phi = InitPhin.Node_Phi;

Set_Phind = readtable('MySet.xlsx','Sheet','Set_Phind');
Set_Tsnd = readtable('MySet.xlsx','Sheet','Set_Tsnd');
Set_Trnd = readtable('MySet.xlsx','Sheet','Set_Trnd');
Set_Hnd = readtable('MySet.xlsx','Sheet','Set_Hnd');
Set_Phind = table2array(Set_Phind);
Set_Tsnd = table2array(Set_Tsnd);
Set_Trnd = table2array(Set_Trnd);
Set_Hnd = table2array(Set_Hnd);