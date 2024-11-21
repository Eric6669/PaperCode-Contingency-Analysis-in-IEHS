% /*
%  * @Descripttion: 
%  * @version: 
%  * @Author: Ke Wang
%  * @Date: 2024-10-19 13:31:22
%  * @LastEditors: Ke Wang
%  * @LastEditTime: 2024-10-19 13:31:29
%  */
a = 1000;
tau = 0.5;
tsim = 300+3600*2; % total simulation time 6h
N = tsim/tau; % 1<=t<=N  N=120
h = 500; % dx = 250m
M = round(len./h); % 1<=x<=M
N_piece = 0;
for k =1:npipes
    N_piece = N_piece + M(k);
end
% filepath = 'CaseII\HSS';
% InitHn = load(fullfile(filepath, 'Hn.mat'));
% InitMn = load(fullfile(filepath, 'Mn.mat'));
% InitPhin = load(fullfile(filepath, 'Phin.mat'));
% InitTsn = load(fullfile(filepath, 'Tsn.mat'));
% InitTrn = load(fullfile(filepath, 'Trn.mat'));

%% Variables
Pipe_Ts = cell(npipes,1);
Pipe_Tr = cell(npipes,1);
Pipe_Ms = cell(npipes,1);
Pipe_Mr = cell(npipes,1);
Pipe_Hs = cell(npipes,1);
Pipe_Hr = cell(npipes,1);
Node_Ts = cell(nnodes,1);
Node_Tr = cell(nnodes,1);
for k = 1:npipes
    Pipe_Ts{k} = 79.8*ones(M(k)+1,N+1);
    Pipe_Tr{k} = 39.96*ones(M(k)+1,N+1);
    Pipe_Ms{k} = 100*ones(M(k)+1,N+1);
    Pipe_Mr{k} = 100*ones(M(k)+1,N+1);
    Pipe_Hs{k} = 100*ones(M(k)+1,N+1);
    Pipe_Hr{k} = 100*ones(M(k)+1,N+1);
end
for k = 1:nnodes
    % Node_Ts{k} = InitTsn.Node_Ts{k};
    % Node_Tr{k} = InitTrn.Node_Tr{k};
    Node_Ts{k} = 79.8*ones(N+1,1);
    Node_Tr{k} = 39.96*ones(N+1,1);
end
Node_Ta = 0;

% Node_M = InitMn.Node_M;
% Node_Hs = InitHn.Node_H;
% Node_Hr = InitHn.Node_H;
% Node_Phi = InitPhin.Node_Phi;

Node_M = 100*ones(nnodes,N+1);
Node_M(ids_connect,:) = 0;
Node_Hs = 100*ones(nnodes,N+1);
Node_Hr = 100*ones(nnodes,N+1);
Node_Phi = 200*ones(nnodes,N+1);
Node_Phi(ids_connect,:) = 0;


% Set_Phind = readtable('MySet.xlsx','Sheet','Set_Phind');
% Set_Tsnd = readtable('MySet.xlsx','Sheet','Set_Tsnd');
% Set_Trnd = readtable('MySet.xlsx','Sheet','Set_Trnd');
Set_Phind = readtable('MySet_full.xlsx','Sheet','Set_Phind');
Set_Tsnd = readtable('MySet_full.xlsx','Sheet','Set_Tsnd');
Set_Trnd = readtable('MySet_full.xlsx','Sheet','Set_Trnd');
Set_Phind = table2array(Set_Phind);
Set_Tsnd = table2array(Set_Tsnd);
Set_Trnd = table2array(Set_Trnd);

Pt = [0,0,0,0];
Phit = [0,0,0];