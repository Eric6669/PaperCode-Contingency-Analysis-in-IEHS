% /*
%  * @Descripttion: 
%  * @version: 
%  * @Author: Ke Wang
%  * @Date: 2025-08-22 13:31:22
%  * @LastEditors: Ke Wang
%  * @LastEditTime: 2025-08-22 13:31:29
%  */
global tau; %#ok<GVMIS>
a = 1000;
tau = 60;
tsim = 300+3600*3; % total simulation time 4h
N = tsim/tau; % 1<=t<=N  N=120
h = 200; % dx = 200m
M = round(len./h); % 1<=x<=M
N_piece = 0;
for k =1:npipes
    N_piece = N_piece + M(k);
end

% %% Variables
% Pipe_Ts = cell(npipes,1);
% Pipe_Tr = cell(npipes,1);
% Pipe_Ms = cell(npipes,1);
% Pipe_Mr = cell(npipes,1);
% Pipe_Hs = cell(npipes,1);
% Pipe_Hr = cell(npipes,1);
% Node_Ts = cell(nnodes,1);
% Node_Tr = cell(nnodes,1);
% for k = 1:npipes
%     Pipe_Ts{k} = 100*ones(M(k)+1,N+1);
%     Pipe_Tr{k} = 60*ones(M(k)+1,N+1);
%     Pipe_Ms{k} = 100*ones(M(k)+1,N+1);
%     Pipe_Mr{k} = 100*ones(M(k)+1,N+1);
%     Pipe_Hs{k} = 100*ones(M(k)+1,N+1);
%     Pipe_Hr{k} = 100*ones(M(k)+1,N+1);
% end
% for k = 1:nnodes
%     Node_Ts{k} = 100*ones(N+1,1);
%     Node_Tr{k} = 60*ones(N+1,1);
% end
% Node_Ta = 0;
% 
% Node_M = 100*ones(nnodes,N+1);
% Node_M(ids_connect,:) = 0;
% Node_Hs = 100*ones(nnodes,N+1);
% Node_Hr = 100*ones(nnodes,N+1);
% Node_Phi = 20*ones(nnodes,N+1);
% Node_Phi(ids_connect,:) = 0;
% 
% nodedata = readmatrix('E:\项目\02 吉林国重\00 算例系统\Standard_case.xlsx', 'Sheet', 'heat_node_1_V1V5_S1');
% Set_Tsnd = 100*ones(24,nsources);
% Set_Trnd = 60*ones(24,nloads);
% 
% Set_Phind = zeros(ceil(tsim/3600),nnodes);
% for t = 1:24
%     for i = 1:nnodes-1
%         if ismember(i,ids_load)
%             Set_Phind(t,i) = nodedata(i+1,t*4+3);
%         end
%     end
% end
% 
% Pt = zeros(N+1,2);
% Phit = zeros(N+1,1);

%% Init
filepath = 'CaseIV\IEHS+HTS\Init';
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

nodedata = readmatrix('E:\项目\02 吉林国重\00 算例系统\Standard_case.xlsx', 'Sheet', 'heat_node_1_V1V5_S1');
Set_Tsnd = 100*ones(24,nsources);
Set_Trnd = 60*ones(24,nloads);

Set_Phind = zeros(ceil(tsim/3600),nnodes);
for t = 1:24
    for i = 1:nnodes
        if ismember(i,ids_load)
            Set_Phind(t,i) = nodedata(i+1,t*4+3);
        end
    end
end

Pt = zeros(N+1,2);
Phit = zeros(N+1,1);