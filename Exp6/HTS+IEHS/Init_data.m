% /*
%  * @Descripttion: 
%  * @version: 
%  * @Author: Ke Wang
%  * @Date: 2024-10-11 15:11:59
%  * @LastEditors: Ke Wang
%  * @LastEditTime: 2024-10-11 15:12:06
%  */
global Set_Eload tau; %#ok<GVMIS>
a = 1000;
tau = 0.5;
tsim = 3600*7; % total simulation time 6h
N = tsim/tau; % 1<=t<=N  N=120
h = 500; % dx = 250m
M = round(len./h); % 1<=x<=M
N_piece = 0;
for k =1:npipes
    N_piece = N_piece + M(k);
end
filepath = 'Exp6\HSS+DHS';
InitHn = load(fullfile(filepath, 'Hn.mat'));
InitMn = load(fullfile(filepath, 'Mn.mat'));
InitPhin = load(fullfile(filepath, 'Phin.mat'));
InitTsn = load(fullfile(filepath, 'Tsn.mat'));
InitTrn = load(fullfile(filepath, 'Trn.mat'));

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
Set_Eload = readtable('ELoad.xlsx','Sheet','ELoad');
Set_Phind = table2array(Set_Phind);
Set_Tsnd = table2array(Set_Tsnd);
Set_Trnd = table2array(Set_Trnd);
Set_Hnd = table2array(Set_Hnd);
Set_Eload = table2array(Set_Eload);