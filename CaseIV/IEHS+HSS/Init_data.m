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
tsim = 3600*4; % total simulation time 24h
N = tsim/tau; % 1<=t<=N
h = 200; % dx = 200m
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
    Pipe_Ts{k} = 100*ones(M(k)+1,N+1);
    Pipe_Tr{k} = 60*ones(M(k)+1,N+1);
end
for k = 1:nnodes
    Node_Ts{k} = 100*ones(N+1,1);
    Node_Tr{k} = 60*ones(N+1,1);
end
Node_Ta = 0;
Pipe_M = 20*ones(npipes,N+1);
Pipe_H = 100*ones(npipes,N+1);
Node_M = 20*ones(nnodes,N+1);
Node_M(ids_connect,:) = 0;
Node_H = 100*ones(nnodes,N+1);
Node_Phi = 20*ones(nnodes,N+1);
Node_Phi(ids_connect,:) = 0;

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


