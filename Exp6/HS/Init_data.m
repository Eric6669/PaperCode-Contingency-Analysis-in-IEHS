% /*
%  * @Descripttion: 
%  * @version: 
%  * @Author: Ke Wang
%  * @Date: 2024-10-11 15:11:59
%  * @LastEditors: Ke Wang
%  * @LastEditTime: 2024-10-11 15:12:06
%  */
tau = 20;
tsim = 3600*6; % total simulation time 12h
N = tsim/tau; % 1<=t<=N  N=120
h = 500; % dx = 250m
M = round(len./h); % 1<=x<=M


N_piece = 0;
for k =1:npipes
    N_piece = N_piece + M(k);
end

Pipe_m = cell(npipes,1);
Pipe_Ts = cell(npipes,1);
Pipe_Tr = cell(npipes,1);
Pipe_To = cell(npipes,1);

Node_m = cell(nnodes,1);
Node_Ts = cell(nnodes,1);
Node_Tr = cell(nnodes,1);
Node_To = cell(nnodes,1);
Node_phi = cell(nnodes,1);
Node_Hs = cell(nnodes,1);

for k = 1:nnodes
    Node_m{k} = zeros(N+1,1);
    Node_Ts{k} = zeros(N+1,1);
    Node_Tr{k} = zeros(N+1,1);
    Node_To{k} = zeros(N+1,1);
end


for k = 1:npipes
    Pipe_m{k} = zeros(N+1,1);
    Pipe_Ts{k} = zeros(M(k)+1,N+1);
    Pipe_Tr{k} = zeros(M(k)+1,N+1);
    Pipe_To{k} = zeros(M(k)+1,N+1);
end

%% Initial conditions(t=1)
Ta = 0;
for k = 1:npipes
    Pipe_Ts{k}(:,1) = (80-Ta)*ones(M(k)+1,1);
    Pipe_Tr{k}(:,1) = (40-Ta)*ones(M(k)+1,1);
end

Phi = cell(nsources+nloads,1);
for k = 1:(nsources+nloads)
    Phi{k} = zeros(N+1,1);
end