% /*
%  * @Descripttion: 
%  * @version: 1.0
%  * @Author: Ke Wang
%  * @Date: 2024-10-30 19:21:27
%  * @LastEditors: Ke Wang
%  * @LastEditTime: 2024-10-30 19:22:21
%  */
global HS_contingency_list x_leak; %#ok<GVMIS>
pipe = [																																																																																																																																																																																																														
	1	2	5328	1.2	0.0004	2.08776
	2	3	5650	0.4	0.0004	2.08917 
	2	4	7664	1.1	0.0004	2.08788
	4	5	1461	0.4	0.0004	2.08884 
	4	6	1099	0.3	0.0004	2.0884
	4	7	910	1.1	0.0004	2.08797
	7	8	705	1.1	0.0004	2.08799
	8	9	973	1.1	0.0004	2.08801
	9	10	618	0.5	0.0004	2.08839
	10	11	1739	0.5	0.0004	2.08982
	9	12	1793	0.8	0.0004	2.08804
	12	13	505	0.3	0.0004	2.08817
	12	14	612	1.1	0.0004	2.08809
	14	15	650	1.1	0.0004	2.08808
	15	16	922	1.1	0.0004	2.08812
	16	17	737.5	0.8	0.0004	2.08817
	17	18	623.26	1	0.0004	2.08821
	18	19	615	1	0.0004	2.08824
	19	20	600	0.8	0.0004	2.08828
	20	21	531	0.8	0.0004	2.08832
	21	22	769	0.8	0.0004	2.08835
	22	23	564	0.8	0.0004	2.08836
	23	24	500	0.8	0.0004	2.08839
	24	25	625	0.8	0.0004	2.08841
	25	26	666	0.8	0.0004	2.08852
	26	27	532	0.4	0.0004	2.08895
	26	28	967	0.8	0.0004	2.08814
	54	48	554	0.8	0.0004	2.08703
	52	53	634.5	0.8	0.0004	2.10099
	50	52	581	1.2	0.0004	2.10097
	50	51	891	0.4	0.0004	2.10112
	49	50	796.8	1.2	0.0004	2.10098
	48	49	520	1.2	0.0004	2.101
	44	48	834	1.2	0.0004	2.10102
	43	44	609	1.2	0.0004	2.10103
	44	46	745	0.4	0.0004	2.10116 
	42	43	673	1	0.0004	2.10105
	44	45	525.14	0.4	0.0004	2.10123
	44	47	545	0.4	0.0004	2.10251 
	40	42	546.2	1	0.0004	2.10106 
	40	41	804	0.4	0.0004	2.10115
	37	40	728.45	1	0.0004	2.10107
	37	38	715	0.4	0.0004	2.10113
	37	39	592	0.4	0.0004	2.1011
	35	37	788	1	0.0004	2.10109
	36	35	575	1	0.0004	2.10112 
	66	65	781.2	0.6	0.0004	2.1012 
	65	64	614.33	0.6	0.0004	2.10121
	64	63	672	0.6	0.0004	2.10121
	63	62	575	0.6	0.0004	2.10123
	62	61	644	0.6	0.0004	2.10125
	61	59	694	0.6	0.0004	2.10126
	59	60	550	0.4	0.0004	2.10128
	59	58	876	0.6	0.0004	2.10127
	% 68	62	909.38	0.2	0.0004	2.1013
	% 69	68	536	0.2	0.0004	2.10137
	% 28	69	651	0.2	0.0004	2.1014
	28	29	685	0.4	0.0004	2.10141
	28	30	697	0.4	0.0004	2.10161
	31	32	744.1	0.6	0.0004	2.10144
	% 32	33	644	0.2	0.0004	2.10158
	32	33	832	0.6	0.0004	2.10155
	33	34	613.5	0.6	0.0004	2.10174
	58	57	553	0.8	0.0004	2.10131
	57	56	790	0.8	0.0004	2.10137
	56	55	643.3	0.8	0.0004	2.10146
	55	54	697.5	0.8	0.0004	2.10175
	28	31	536	0.6	0.0004	2.10254 
	34	35	636.5	0.7	0.0004	2.0881 	 
];

node = [																																																																																																																																																																																																														
	% node	load(kJ)	Tsmin	Tsmax	Trmin	Trmax	Prmin	Prmax type																																																																																																																																																																																																					
	1 0 0 % CHP2																																																																																																																																																																																																		
	2 1 1																																																																																																																																																																																																					
	3 1 2																																																																																																																																																																																																				
	4 1 1																																																																																																																																																																																																				
	5 1 2																																																																																																																																																																																																			
	6 1 2																																																																																																																																																																																																						
	7 1 1																																																																																																																																																																																																				
	8 1 1																																																																																																																																																																																																				
	9 1 1																																																																																																																																																																																																				
	10 1 1																																																																																																																																																																																																				
	11 1 2																																																																																																																																																																																																				
	12 1 1																																																																																																																																																																																																				
	13 1 2																																																																																																																																																																																																				
	14 1 1																																																																																																																																																																																																				
	15 1 1																																																																																																																																																																																																				
	16 1 1																																																																																																																																																																																																				
	17 1 1																																																																																																																																																																																																				
	18 1 1																																																																																																																																																																																																				
	19 1 1																																																																																																																																																																																																				
	20 1 1																																																																																																																																																																																																				
	21 1 1																																																																																																																																																																																																				
	22 1 1																																																																																																																																																																																																				
	23 1 1																																																																																																																																																																																																				
	24 1 1																																																																																																																																																																																																				
	25 1 1																																																																																																																																																																																																				
	26 1 1																																																																																																																																																																																																				
	27 1 2																																																																																																																																																																																																				
	28 1 1																																																																																																																																																																																																				
	29 1 2																																																																																																																																																																																																				
	30 1 2																																																																																																																																																																																																				
	31 1 1																																																																																																																																																																																																				
	32 1 1																																																																																																																																																																																																				
	% 33 1 2																																																																																																																																																																																																				
	33 1 1																																																																																																																																																																																																				
	34 1 1																																																																																																																																																																																																				
	35 1 1																																																																																																																																																																																																				
	36 2 0	% EB																																																																																																																																																																																																			
	37 1 1																																																																																																																																																																																																				
	38 1 2																																																																																																																																																																																																				
	39 1 2																																																																																																																																																																																																				
	40 1 1																																																																																																																																																																																																				
	41 1 2																																																																																																																																																																																																				
	42 1 1																																																																																																																																																																																																				
	43 1 1																																																																																																																																																																																																				
	44 1 1																																																																																																																																																																																																				
	45 1 2																																																																																																																																																																																																				
	46 1 2																																																																																																																																																																																																				
	47 1 2																																																																																																																																																																																																			
	48 1 1																																																																																																																																																																																																				
	49 1 1																																																																																																																																																																																																				
	50 1 1																																																																																																																																																																																																				
	51 1 2																																																																																																																																																																																																				
	52 1 1																																																																																																																																																																																																				
	53 1 2																																																																																																																																																																																																				
	54 1 1																																																																																																																																																																																																				
	55 1 1																																																																																																																																																																																																				
	56 1 1																																																																																																																																																																																																				
	57 1 1																																																																																																																																																																																																				
	58 1 1																																																																																																																																																																																																				
	59 1 1																																																																																																																																																																																																				
	60 1 2																																																																																																																																																																																																				
	61 1 1																																																																																																																																																																																																				
	62 1 1																																																																																																																																																																																																				
	63 1 1																																																																																																																																																																																																				
	64 1 1																																																																																																																																																																																																				
	65 1 1																																																																																																																																																																																																				
	66 2 0	% CHP1																																																																																																																																																																																															
	% 68 1 1																																																																																																																																																																																																				
	% 69 1 1																																																																																																																																																																																																			
];


%% HS contingency
if HS_contingency_list ~= 0
    virtual_node = [70 1 2];
    node = vertcat(node, virtual_node);
    virtual_pipe1 = [pipe(HS_contingency_list,1) 70 x_leak pipe(HS_contingency_list,4:6)];
    virtual_pipe2 = [70 pipe(HS_contingency_list,2) pipe(HS_contingency_list,3)-x_leak pipe(HS_contingency_list,4:6)];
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
% lamda = 0.2*ones(npipes,1);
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