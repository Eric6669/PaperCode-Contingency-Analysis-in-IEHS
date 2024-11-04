% /*
%  * @Descripttion: 
%  * @version: 
%  * @Author: Ke Wang
%  * @Date: 2024-10-19 13:29:58
%  * @LastEditors: Ke Wang
%  * @LastEditTime: 2024-10-19 13:31:08
%  */
global HS_contingency_list x_leak; %#ok<GVMIS>
pipe = [	
    % fnode	tnode	length (m)	diameter (m) roughness // transfer resistance
    1	2	3500	0.5 0.0005 0.2
    2	3	2000	0.5 0.0005 0.2
    3	4	2000	0.3 0.0005 0.2
    2	5	2000	0.3 0.0005 0.2
    3	6	2000	0.3 0.0005 0.2
    % 1	2	500	0.5 0.0005 0.2
    % 2	3	500	0.5 0.0005 0.2
];

node = [	
    % node	type//(source 0 connect 1 load 2)
    1 0 0
    2 1 1
    3 1 1
    4 1 2
    5 1 2
    6 1 2
    % 1 0 0
    % 2 1 1
    % 3 1 2
];

%% HS contingency
if HS_contingency_list ~= 0
    virtual_node = [7 1 2];
    node = vertcat(node, virtual_node);
    virtual_pipe1 = [pipe(HS_contingency_list,1) 7 x_leak pipe(HS_contingency_list,4:6)];
    virtual_pipe2 = [7 pipe(HS_contingency_list,2) pipe(HS_contingency_list,3)-x_leak pipe(HS_contingency_list,4:6)];
    pipe(HS_contingency_list,:) = [];
    pipe = [pipe; virtual_pipe1; virtual_pipe2];
end

nnodes = length(node(:,1));
npipes = length(pipe(:,1));
nsources = 0; nloads = 0; nconnects = 0;
for i = 1:nnodes
    if node(i,3) == 0
        nsources = nsources+1;
    elseif node(i,3) == 1
        nconnects = nconnects+1;
    elseif node(i,3) == 2
        nloads = nloads+1;
    end
end

len = pipe(:,3);
D = pipe(:,4);
rough = pipe(:,5);
lamda = pipe(:,6); 
s = pi*D.*D/4; % area of cross-section of pipe   

C =  4182; % (J*kg^(-1)*K^(-1))
rho = 1e3; %(kg*m^(-3))
Pbase = 1e6;
g = 9.81;
viscosity=.294e-6; % temp is 100deg,unit:m2/s kinematic viscosity

% network incidence matrix Ah
A = [];
for i = 1:npipes
    A = [A; pipe(i,1) i -1];
end
for i = 1:npipes
    A = [A; pipe(i,2) i 1];
end
A=A';  
Ah = sparse(A(1,:),A(2,:),A(3,:),nnodes,npipes);
Ahs = Ah;
Ahr = Ah;

Aa = full(Ah);
index_refNode = find(node(:,2) == 0); % reference node
Aa(index_refNode,:) = []; % basic node-branch incidence matrix

nloops = 2 - nnodes + npipes -1; % number of basic loops; Euler's Planar Formula

if nloops > 1e-06 
	isAnnular = 1; % Annular network
	isDendritic = 0;
	Arref = rref(Aa); % Reduced row echelon form
	At = Arref; % block matrix A ~ [At Al]
	Al = Arref;
	index_t = find(sum(abs(Arref)) == 1); % the column index of At and Bt
	index_l = setdiff(1:npipes,index_t); % the column index of Al and Al_b_l
	At(:,index_l) = []; % tree matrix
	Al(:,index_t) = []; % lian zhi matrix
	Bt = (-At\Al)'; % Bt' = -At\Al
	% change the column order
	Bh = zeros(npipes-rank(Aa),npipes);
	Bh(:,index_t) = Bt;
	Bh(:,index_l) = eye(numel(index_l));
else 
	isAnnular = 0;
	isDendritic = 1; % Dendritic network
	Bh = 0;
end
Afull = full(Ah);
ids_source = find(node(:,3)==0); ids_connect = find(node(:,3)==1);  ids_load = find(node(:,3)==2);
if length(ids_source)>1
    ids_unbalance_source = ids_source(2:end);
else 
    ids_unbalance_source = [];
end
ids_balance_source = setdiff(ids_source, ids_unbalance_source);
