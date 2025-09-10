% /*
%  * @Descripttion: 
%  * @version: 
%  * @Author: Ke Wang
%  * @Date: 2025-08-22
%  * @LastEditors: Ke Wang
%  * @LastEditTime: 2025-08-22
%  */
global tau; %#ok<GVMIS>
tau = 60;
tsim = 3600*1; % total simulation time 24h
N = tsim/tau; % 1<=t<=N
h = 200; % dx = 200m
M = round(len./h); % 1<=x<=M
N_piece = 0;
for k =1:npipes
    N_piece = N_piece + M(k);
end

% %% Variables
% Pipe_Ts = cell(npipes,1);
% Pipe_Tr = cell(npipes,1);
% Node_Ts = cell(nnodes,1);
% Node_Tr = cell(nnodes,1);
% for k = 1:npipes
%     Pipe_Ts{k} = 100*ones(M(k)+1,N+1);
%     Pipe_Tr{k} = 60*ones(M(k)+1,N+1);
% end
% for k = 1:nnodes
%     Node_Ts{k} = 100*ones(N+1,1);
%     Node_Tr{k} = 60*ones(N+1,1);
% end
% Node_Ta = 0;
% Pipe_M = 20*ones(npipes,N+1);
% Pipe_H = 100*ones(npipes,N+1);
% Node_M = 20*ones(nnodes,N+1);
% Node_M(ids_connect,:) = 0;
% Node_H = 100*ones(nnodes,N+1);
% Node_Phi = 20*ones(nnodes,N+1);
% Node_Phi(ids_connect,:) = 0;
% 
% nodedata = readmatrix('E:\项目\02 吉林国重\00 算例系统\Standard_case.xlsx', 'Sheet', 'heat_node_1_V1V5_S1');
% Set_Tsnd = 100*ones(24,nsources);
% Set_Trnd = 60*ones(24,nloads);
% 
% Set_Phind = zeros(ceil(tsim/3600),nnodes);
% for t = 1:24
%     for i = 1:nnodes
%         if ismember(i,ids_load)
%             Set_Phind(t,i) = nodedata(i+1,t*4+3);
%         end
%     end
% end

%% Init
filepath = 'CaseIV\IEHS+HSS\Init';
Pipe_Ts_Init = load(fullfile(filepath, 'Pipe_Ts.mat'));
Pipe_Tr_Init = load(fullfile(filepath, 'Pipe_Tr.mat'));
Pipe_M_Init = load(fullfile(filepath, 'Pipe_M.mat'));
Pipe_H_Init = load(fullfile(filepath, 'Pipe_H.mat'));
Node_Ts_Init = load(fullfile(filepath, 'Node_Ts.mat'));
Node_Tr_Init = load(fullfile(filepath, 'Node_Tr.mat'));
Node_H_Init = load(fullfile(filepath, 'Node_H.mat'));
Node_M_Init = load(fullfile(filepath, 'Node_M.mat'));
Node_Phi_Init = load(fullfile(filepath, 'Node_Phi.mat'));

%% Variables
Pipe_Ts = cell(npipes,1);
Pipe_Tr = cell(npipes,1);
Pipe_M = zeros(npipes,N+1);
Pipe_H = zeros(npipes,N+1);
Node_Ts = cell(nnodes,1);
Node_Tr = cell(nnodes,1);
Node_M = zeros(nnodes,N+1);
Node_Phi = zeros(nnodes,N+1);
Node_H = zeros(nnodes,N+1);

for k = 1:npipes
    Pipe_Ts{k} = repmat(Pipe_Ts_Init.Pipe_Ts{k},1,N+1);
    Pipe_Tr{k} = repmat(Pipe_Tr_Init.Pipe_Tr{k},1,N+1);
    Pipe_M(k,:) = Pipe_M_Init.Pipe_M(k)*ones(1,N+1);
    Pipe_H(k,:)  = Pipe_H_Init.Pipe_H(k)*ones(1,N+1);
end
for k = 1:nnodes
    Node_Ts{k} = Node_Ts_Init.Node_Ts{k}*ones(N+1,1);
    Node_Tr{k} = Node_Tr_Init.Node_Tr{k}*ones(N+1,1);
    Node_M(k,:) = Node_M_Init.Node_M(k)*ones(1,N+1);
    Node_Phi(k,:) = Node_Phi_Init.Node_Phi(k)*ones(1,N+1);
    Node_H(k,:) = Node_H_Init.Node_H(k)*ones(1,N+1);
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
