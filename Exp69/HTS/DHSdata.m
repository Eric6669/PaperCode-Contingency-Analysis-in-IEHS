% /*
%  * @Descripttion: 
%  * @version: 
%  * @Author: Ke Wang
%  * @Date: 2024-10-30 19:21:27
%  * @LastEditors: Ke Wang
%  * @LastEditTime: 2024-10-30 19:22:21
%  */
global HS_contingency_list x_leak; %#ok<GVMIS>
pipe = [																																																																																																																																																																																																														
	1	2	5328	1.2	0.0004	2.08776
	2	3	5650	0.23	0.0004	2.08917 
	2	4	7664	1.1	0.0004	2.08788
	4	5	1461	0.2	0.0004	2.08884 
	4	6	1099	0.3	0.0004	2.0884
	4	7	910	1.1	0.0004	2.08797
	7	8	705	1.1	0.0004	2.08799
	8	9	973	1.1	0.0004	2.08801
	9	10	618	0.5	0.0004	2.08839
	10	11	1739	0.5	0.0004	2.08982
	9	12	1793	0.8	0.0004	2.08804
	12	13	505	0.15	0.0004	2.08817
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
	26	27	532	0.2	0.0004	2.08895
	26	28	967	0.8	0.0004	2.08814
	55	49	554	0.8	0.0004	2.08703
	53	54	634.5	0.8	0.0004	2.10099
	51	53	581	1.2	0.0004	2.10097
	51	52	491	0.4	0.0004	2.10112
	50	51	796.8	1.2	0.0004	2.10098
	49	50	520	1.2	0.0004	2.101
	45	49	834	1.2	0.0004	2.10102
	44	45	609	1.2	0.0004	2.10103
	45	47	745	0.1	0.0004	2.10116 
	43	44	673	1	0.0004	2.10105
	45	46	525.14	0.2	0.0004	2.10123
	45	48	545	0.1	0.0004	2.10251 
	41	43	546.2	1	0.0004	2.10106 
	41	42	804	0.2	0.0004	2.10115
	38	41	728.45	1	0.0004	2.10107
	38	39	715	0.2	0.0004	2.10113
	38	40	592	0.2	0.0004	2.1011
	36	38	788	1	0.0004	2.10109
	37	36	575	1	0.0004	2.10112 
	67	66	481.2	0.6	0.0004	2.1012 
	66	65	314.33	0.6	0.0004	2.10121
	65	64	372	0.6	0.0004	2.10121
	64	63	575	0.6	0.0004	2.10123
	63	62	244	0.6	0.0004	2.10125
	62	60	694	0.6	0.0004	2.10126
	60	61	550	0.2	0.0004	2.10128
	60	59	476	0.6	0.0004	2.10127
	68	62	909.38	0.2	0.0004	2.1013
	69	68	536	0.2	0.0004	2.10137
	28	69	651	0.2	0.0004	2.1014
	28	29	485	0.2	0.0004	2.10141
	28	30	497	0.2	0.0004	2.10161
	31	32	244.1	0.6	0.0004	2.10144
	32	33	644	0.2	0.0004	2.10158
	32	34	332	0.6	0.0004	2.10155
	34	35	413.5	0.6	0.0004	2.10174
	59	58	553	0.8	0.0004	2.10131
	58	57	490	0.8	0.0004	2.10137
	57	56	543.3	0.8	0.0004	2.10146
	56	55	597.5	0.8	0.0004	2.10175
	28	31	436	0.6	0.0004	2.10254 
	35	36	636.5	0.7	0.0004	2.0881 	 																																																																																																																																																																																															
];

node = [																																																																																																																																																																																																														
	% node	load(kJ)	Tsmin	Tsmax	Trmin	Trmax	Prmin	Prmax type																																																																																																																																																																																																					
	1 0	0 % CHP2																																																																																																																																																																																																		
	2 1	1																																																																																																																																																																																																					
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
	33 1 2																																																																																																																																																																																																				
	34 1 1																																																																																																																																																																																																				
	35 1 1																																																																																																																																																																																																				
	36 1 1																																																																																																																																																																																																				
	37 2 0	% EB																																																																																																																																																																																																			
	38 1 1																																																																																																																																																																																																				
	39 1 2																																																																																																																																																																																																				
	40 1 2																																																																																																																																																																																																				
	41 1 1																																																																																																																																																																																																				
	42 1 2																																																																																																																																																																																																				
	43 1 1																																																																																																																																																																																																				
	44 1 1																																																																																																																																																																																																				
	45 1 1																																																																																																																																																																																																				
	46 1 2																																																																																																																																																																																																				
	47 1 2																																																																																																																																																																																																				
	48 1 2																																																																																																																																																																																																			
	49 1 1																																																																																																																																																																																																				
	50 1 1																																																																																																																																																																																																				
	51 1 1																																																																																																																																																																																																				
	52 1 2																																																																																																																																																																																																				
	53 1 1																																																																																																																																																																																																				
	54 1 2																																																																																																																																																																																																				
	55 1 1																																																																																																																																																																																																				
	56 1 1																																																																																																																																																																																																				
	57 1 1																																																																																																																																																																																																				
	58 1 1																																																																																																																																																																																																				
	59 1 1																																																																																																																																																																																																				
	60 1 1																																																																																																																																																																																																				
	61 1 2																																																																																																																																																																																																				
	62 1 1																																																																																																																																																																																																				
	63 1 2																																																																																																																																																																																																				
	64 1 2																																																																																																																																																																																																				
	65 1 2																																																																																																																																																																																																				
	66 1 2																																																																																																																																																																																																				
	67 2 0	% CHP1																																																																																																																																																																																															
	68 1 1																																																																																																																																																																																																				
	69 1 1																																																																																																																																																																																																		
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
    ids_unbalance_source = ids_source(2:end);
else 
    ids_unbalance_source = [];
end
ids_balance_source = setdiff(ids_source, ids_unbalance_source);