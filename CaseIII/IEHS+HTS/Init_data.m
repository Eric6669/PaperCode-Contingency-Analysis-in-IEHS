% /*
%  * @Descripttion: 
%  * @version: 
%  * @Author: Ke Wang
%  * @Date: 2024-10-19 13:31:22
%  * @LastEditors: Ke Wang
%  * @LastEditTime: 2024-10-19 13:31:29
%  */
a = 1000;
tau = 60;
tsim = 3600*2; % total simulation time 6h
N = tsim/tau; % 1<=t<=N  N=120
h = 500; % dx = 250m
M = round(len./h); % 1<=x<=M
N_piece = 0;
for k =1:npipes
    N_piece = N_piece + M(k);
end

%% Init
filepath = 'CaseIII\IEHS+HTS\Init';
Pipe_Ts_Init = load(fullfile(filepath, 'Pipe_Ts.mat'));
Pipe_Tr_Init = load(fullfile(filepath, 'Pipe_Tr.mat'));
Pipe_Ms_Init = load(fullfile(filepath, 'Pipe_Ms.mat'));
Pipe_Mr_Init = load(fullfile(filepath, 'Pipe_Mr.mat'));
Pipe_Hs_Init = load(fullfile(filepath, 'Pipe_Hs.mat'));
Pipe_Hr_Init = load(fullfile(filepath, 'Pipe_Hr.mat'));
Node_Ts_Init = load(fullfile(filepath, 'Node_Ts.mat'));
Node_Tr_Init = load(fullfile(filepath, 'Node_Tr.mat'));
Node_Hs_Init = load(fullfile(filepath, 'Node_Hs.mat'));
Node_Hr_Init = load(fullfile(filepath, 'Node_Hr.mat'));
Node_M_Init = load(fullfile(filepath, 'Node_M.mat'));
Node_Phi_Init = load(fullfile(filepath, 'Node_Phi.mat'));

%% Variables
Pipe_Ts = cell(npipes,1);
Pipe_Tr = cell(npipes,1);
Pipe_Ms = cell(npipes,1);
Pipe_Mr = cell(npipes,1);
Pipe_Hs = cell(npipes,1);
Pipe_Hr = cell(npipes,1);
Node_Ts = cell(nnodes,1);
Node_Tr = cell(nnodes,1);
Node_M = zeros(nnodes,N+1);
Node_Phi = zeros(nnodes,N+1);
Node_Hs = zeros(nnodes,N+1);
Node_Hr = zeros(nnodes,N+1);

for k = 1:npipes
    Pipe_Ts{k} = repmat(Pipe_Ts_Init.Pipe_Ts{k},1,N+1);
    Pipe_Tr{k} = repmat(Pipe_Tr_Init.Pipe_Tr{k},1,N+1);
    Pipe_Ms{k} = repmat(Pipe_Ms_Init.Pipe_Ms{k},1,N+1);
    Pipe_Mr{k} = repmat(Pipe_Mr_Init.Pipe_Mr{k},1,N+1);
    Pipe_Hs{k} = repmat(Pipe_Hs_Init.Pipe_Hs{k},1,N+1);
    Pipe_Hr{k} = repmat(Pipe_Hr_Init.Pipe_Hr{k},1,N+1);
end
for k = 1:nnodes
    Node_Ts{k} = Node_Ts_Init.Node_Ts{k}*ones(N+1,1);
    Node_Tr{k} = Node_Tr_Init.Node_Tr{k}*ones(N+1,1);
    Node_M(k,:) = Node_M_Init.Node_M(k)*ones(1,N+1);
    Node_Phi(k,:) = Node_Phi_Init.Node_Phi(k)*ones(1,N+1);
    Node_Hs(k,:) = Node_Hs_Init.Node_Hs(k)*ones(1,N+1);
    Node_Hr(k,:) = Node_Hr_Init.Node_Hr(k)*ones(1,N+1);
end
Node_Ta = 0;

Set_Phind = readtable('MySet.xlsx','Sheet','Set_Phind');
Set_Tsnd = readtable('MySet.xlsx','Sheet','Set_Tsnd');
Set_Trnd = readtable('MySet.xlsx','Sheet','Set_Trnd');
Set_Phind = table2array(Set_Phind);
Set_Tsnd = table2array(Set_Tsnd);
Set_Trnd = table2array(Set_Trnd);

Pt = [0,0];
Phit = [0,0];

%% Variables
% Pipe_Ts = cell(npipes,1);
% Pipe_Tr = cell(npipes,1);
% Pipe_Ms = cell(npipes,1);
% Pipe_Mr = cell(npipes,1);
% Pipe_Hs = cell(npipes,1);
% Pipe_Hr = cell(npipes,1);
% Node_Ts = cell(nnodes,1);
% Node_Tr = cell(nnodes,1);
% for k = 1:npipes
%     Pipe_Ts{k} = 85*ones(M(k)+1,N+1);
%     Pipe_Tr{k} = 50*ones(M(k)+1,N+1);
%     Pipe_Ms{k} = 100*ones(M(k)+1,N+1);
%     Pipe_Mr{k} = 100*ones(M(k)+1,N+1);
%     Pipe_Hs{k} = 100*ones(M(k)+1,N+1);
%     Pipe_Hr{k} = 100*ones(M(k)+1,N+1);
% end
% for k = 1:nnodes
%     Node_Ts{k} = 85*ones(N+1,1);
%     Node_Tr{k} = 50*ones(N+1,1);
% end
% Node_Ta = 0;
% 
% Node_M = 100*ones(nnodes,N+1);
% Node_M(ids_connect,:) = 0;
% Node_Hs = 100*ones(nnodes,N+1);
% Node_Hr = 100*ones(nnodes,N+1);
% Node_Phi = 200*ones(nnodes,N+1);
% Node_Phi(ids_connect,:) = 0;
% 
% Set_Phind = readtable('MySet.xlsx','Sheet','Set_Phind');
% Set_Tsnd = readtable('MySet.xlsx','Sheet','Set_Tsnd');
% Set_Trnd = readtable('MySet.xlsx','Sheet','Set_Trnd');
% Set_Phind = table2array(Set_Phind);
% Set_Tsnd = table2array(Set_Tsnd);
% Set_Trnd = table2array(Set_Trnd);
% 
% Pt = [0,0];
% Phit = [0,0];