tau = 60*60; % dt = 60min
tsim = 3600*12; % total simulation time 12h
N = tsim/tau; % 1<=t<=N  N=120
h = 250; % dx = 250m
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

for k = 1:nnodes
    Node_m{k} = zeros(N,1);
    Node_Ts{k} = zeros(N,1);
    Node_Tr{k} = zeros(N,1);
    Node_To{k} = zeros(N,1);
end
for k = 1:npipes
    Pipe_m{k} = zeros(N,1);
    Pipe_Ts{k} = zeros(M(k)+1,N);
    Pipe_Tr{k} = zeros(M(k)+1,N);
    Pipe_To{k} = zeros(M(k)+1,N);
end

%% Initial conditions(t=1)
Ta = 0;
for k = 1:npipes
    Pipe_Ts{k}(:,1) = (70-Ta)*ones(M(k)+1,1);
    Pipe_Tr{k}(:,1) = (30-Ta)*ones(M(k)+1,1);
end

%% Source Ts
Source_Ts  = [70 70 73 73 75 75 73 73 72 72 70];


%% variables in each time step
m = [300; 140; 160];
mnode = Ah*m;
% node temperature
Ta = 0*ones(nnodes,1);
% assume load supply temperature 
Ts = 75*ones(nnodes,1)-Ta; 
% assume source return temperature
To = 40*ones(nnodes,1)-Ta;
Tr = To; 