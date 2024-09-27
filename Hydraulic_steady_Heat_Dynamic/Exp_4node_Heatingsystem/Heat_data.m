pipe = [	
    % fnode	tnode	length (m)	diameter (m) roughness transfer resistance
    1	2	2288	0.5 0.201 0.321
    2	3	1487.5	0.3 0.307 0.21
    2	4	1255	0.3 0.307 0.21
];

node = [	
    % node type
    1 0
    2 1
    3 1
    4 1
];

% Phi load
Phid = -[
    20 30
    20 30
    22 32
    22 32
    25 35
    25 35
    24 32
    24 32
    22 30
    22 30
    20 30
]';


nnodes = length(node(:,1));
npipes = length(pipe(:,1));
nloads = 2;
nsources = 1;
nconnects = 1;
D = pipe(:,4);
lamda = pipe(:,6); 
R = 1./lamda; % heat resistance
rough = pipe(:,5);
s = pi*D.*D/4; % area of cross-section of pipe   
len = pipe(:,3);

C = 4182; % (J*kg^(-1)*K^(-1))																																																																																																																																																																																																														
rho = 1e3; %(kg*m^(-3))																																																																																																																																																																																																														
Pbase	= 1e6;	%	base	
g = 9.81; % Gravitational acceleration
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
AAA = full(Ah);