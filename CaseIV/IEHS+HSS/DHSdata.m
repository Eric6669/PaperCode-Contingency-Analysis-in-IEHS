clc; global HS_contingency_list x_leak; %#ok<GVMIS>

pipedata = readmatrix('E:\项目\02 吉林国重\00 算例系统\Standard_case.xlsx', 'Sheet', 'DHS');
pipe = pipedata(:,[2:5,8:9]);

nodedata = readtable('E:\项目\02 吉林国重\00 算例系统\Standard_case.xlsx', 'Sheet', 'heat_node_1_V1V5_S1');

nnodes = height(nodedata);
node = zeros(nnodes,3);
for i = 1:nnodes
    node(i,1) = i;
end

colNames = nodedata.Properties.VariableNames;

% source 0 connect 1 load 2
for i = 1:nnodes
    currentType = nodedata{i,3}; 
    
    if iscell(currentType)
        currentType = currentType{1};
    end
    
    if strcmpi(currentType, 'source')
        node(i,2) = 0;
        node(i,3) = 0;
    elseif strcmpi(currentType, 'connect')
        node(i,2) = 1; 
        node(i,3) = 1;
    elseif strcmpi(currentType, 'load')
        node(i,2) = 1; 
        node(i,3) = 2;
    end
end


% %% HS contingency
% if HS_contingency_list ~= 0
%     virtual_node = [226 1 2];
%     node = vertcat(node, virtual_node);
%     virtual_pipe1 = [pipe(HS_contingency_list,1) 226 x_leak pipe(HS_contingency_list,4:6)];
%     virtual_pipe2 = [226 pipe(HS_contingency_list,2) pipe(HS_contingency_list,3)-x_leak pipe(HS_contingency_list,4:6)];
%     pipe(HS_contingency_list,:) = [];
%     pipe = [pipe; virtual_pipe1; virtual_pipe2];
% end
% 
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
% len = pipe(:,3);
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
    ids_unbalance_source = ids_source(1);
else 
    ids_unbalance_source = [];
end
ids_balance_source = setdiff(ids_source, ids_unbalance_source);
