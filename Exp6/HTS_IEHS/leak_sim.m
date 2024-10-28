% /*
%  * @Descripttion: 
%  * @version: 
%  * @Author: Ke Wang
%  * @Date: 2024-10-28 15:55:38
%  * @LastEditors: Ke Wang
%  * @LastEditTime: 2024-10-28 16:43:40
%  */

clear;clc;close all;
global P_chp0_hslack EPS_contingency_list t_eps_contingency HS_contingency_list x_leak t; %#ok<GVMIS>
fprintf(' ======================================== \n');
fprintf(' 1. Euler Implicit scheme\n 2. Central Implicit scheme\n 3. Method of characteristics scheme\n');
scheme_hydraulic = input('Selected Hydraulic Scheme:\n');
scheme_thermal = input('Selected Thermal Scheme:\n');
fprintf(' ======================================== \n');
EPS_contingency_list = 0; t_eps_contingency = 28801;
HS_contingency_list = 2; t_leak = 28801; x_leak = 1000; d_leak = 0.03; s_leak = pi*d_leak*d_leak/4;
DHSdata;Init_data;
tic
for t = 1:N
    %% HSS + DHS
    hydraulic_err = 1; thermal_err = 1;
    while hydraulic_err > 1e-4 || thermal_err > 1e-4
        %% Numerical methods parameters
        Kf = 0.005*ones(npipes,1);
        CIS_miu1 = 2*C.*rho.*s.*h.*lamda;
        CIS_miu2 = 2*C.*tau.*lamda;
        CIS_miu3 = tau*h;
        MOC_beta1 = a./rho./g./s;
        MOC_beta2 = a.*Kf.*tau./(2*rho.*rho.*g.*s.*s.*D);
        %% HTS
        %% fw
        % fw1
        dfw11 = cell(npipes,1); dfw12 = cell(npipes,1);
        for k = 1:npipes
            dfw11{k} = zeros(M(k),1);
            dfw12{k} = zeros(M(k),1);
        end
        for k = 1:npipes
            switch scheme_hydraulic
                case 1
                    % EIS
                    for i = 1:M(k)
                        dfw11{k}(i) = (Pipe_H{k}(i+1,t+1)-Pipe_H{k}(i+1,t))/tau + (Pipe_M{k}(i+1,t+1)-Pipe_M{k}(i,t+1))/h*a*a/rho/g/s(k);
                        dfw12{k}(i) = (Pipe_H{k}(i+1,t+1)-Pipe_H{k}(i,t+1))*g/h + (Pipe_M{k}(i+1,t+1)-Pipe_M{k}(i+1,t))/rho/s(k)/tau + Pipe_M{k}(i+1,t+1)*Pipe_M{k}(i+1,t+1)*Kf(k)/2/D(k)/rho/rho/s(k)/s(k);
                    end
                case 2
                    % CIS
                    for i = 1:M(k)
                        dfw11{k}(i) = (Pipe_H{k}(i,t+1)-Pipe_H{k}(i,t)+Pipe_H{k}(i+1,t+1)-Pipe_H{k}(i+1,t))/tau + (Pipe_M{k}(i+1,t)-Pipe_M{k}(i,t)+Pipe_M{k}(i+1,t+1)-Pipe_M{k}(i,t+1))/h*a*a/rho/g/s(k);
                        dfw12{k}(i) = (Pipe_H{k}(i+1,t)-Pipe_H{k}(i,t)+Pipe_H{k}(i+1,t+1)-Pipe_H{k}(i,t+1))*g/h + (Pipe_M{k}(i+1,t+1)-Pipe_M{k}(i+1,t)+Pipe_M{k}(i,t+1)-Pipe_M{k}(i,t))/tau/rho/s(k) + (Pipe_M{k}(i,t)^2+Pipe_M{k}(i,t+1)^2+Pipe_M{k}(i+1,t)^2+Pipe_M{k}(i+1,t+1)^2)/4*Kf(k)/D(k)/rho/rho/s(k)/s(k);  
                    end
                case 3
                    % MOC
                    for i = 1:M(k)
                        dfw11{k}(i) = Pipe_H{k}(i+1,t+1) - Pipe_H{k}(i,t) + MOC_beta1(k)*(Pipe_M{k}(i+1,t+1) - Pipe_M{k}(i,t)) + MOC_beta2(k)*(Pipe_M{k}(i,t))^2;
                        dfw12{k}(i) = Pipe_H{k}(i+1,t) - Pipe_H{k}(i,t+1) + MOC_beta1(k)*(Pipe_M{k}(i,t+1) - Pipe_M{k}(i+1,t)) + MOC_beta2(k)*(Pipe_M{k}(i+1,t))^2;
                    end
            end 
        end 
        fw1 = [vertcat(dfw11{:});vertcat(dfw12{:})];

        % Jfw11M Jfw12M Jfw11H Jfw11H
        Pipe_Jfw11M = cell(npipes,1); Pipe_Jfw11H = cell(npipes,1);
        Pipe_Jfw12M = cell(npipes,1); Pipe_Jfw12H = cell(npipes,1);
        for k = 1:npipes
            Pipe_Jfw11M{k} = zeros(M(k),M(k)+1);
            Pipe_Jfw11H{k} = zeros(M(k),M(k)+1);
            Pipe_Jfw12M{k} = zeros(M(k),M(k)+1);
            Pipe_Jfw12H{k} = zeros(M(k),M(k)+1);
        end
        for k = 1:npipes
            switch scheme_hydraulic
                case 1
                    % EIS
                    for i = 1:M(k)
                        Pipe_Jfw11M{k}(i,i) = -a*a/rho/g/s(k)/h;
                        Pipe_Jfw11M{k}(i,i+1) = a*a/rho/g/s(k)/h;
                        Pipe_Jfw12M{k}(i,i+1) = 1/rho/s(k)/tau+2*Kf(k)*Pipe_M{k}(i+1,t+1)/2/D(k)/rho/rho/s(k)/s(k);
                        Pipe_Jfw11H{k}(i,i+1) = 1/tau;
                        Pipe_Jfw12H{k}(i,i) = -g/h;
                        Pipe_Jfw12H{k}(i,i+1) = g/h;
                    end
                case 2
                    % CIS
                    for i = 1:M(k)
                        Pipe_Jfw11M{k}(i,i) = -a*a/rho/g/s(k)/h;
                        Pipe_Jfw11M{k}(i,i+1) = a*a/rho/g/s(k)/h;
                        Pipe_Jfw12M{k}(i,i) =  1/rho/s(k)/tau + Kf(k)/D(k)/rho/rho/s(k)/s(k)/4*Pipe_M{k}(i,t+1);
                        Pipe_Jfw12M{k}(i,i+1) = 1/rho/s(k)/tau + Kf(k)/D(k)/rho/rho/s(k)/s(k)/4*Pipe_M{k}(i+1,t+1);
                        Pipe_Jfw11H{k}(i,i) = 1/tau;
                        Pipe_Jfw11H{k}(i,i+1) = 1/tau;
                        Pipe_Jfw12H{k}(i,i) = -g/h;
                        Pipe_Jfw12H{k}(i,i+1) = g/h;
                    end
                case 3
                    % MOC
                    MOC_beta1 = a./rho./g./s;
                    MOC_beta2 = Kf.*h./(2*rho^2*g.*s.*s.*D);
                    for i = 1:M(k)
                        Pipe_Jfw11M{k}(i,i+1) = MOC_beta1(k);
                        Pipe_Jfw12M{k}(i,i) = MOC_beta1(k);
                        Pipe_Jfw11H{k}(i,i+1) = 1;
                        Pipe_Jfw12H{k}(i,i) = -1;
                    end
            end
        end
        Jfw1M = [blkdiag(Pipe_Jfw11M{:}) ; blkdiag(Pipe_Jfw12M{:})];
        Jfw1H = [blkdiag(Pipe_Jfw11H{:}) ; blkdiag(Pipe_Jfw12H{:})];

        %% fw2
        dfw21 = cell(npipes,1); dfw22 = cell(npipes,1);
        for k = 1:npipes
            node2pipe = find(Ah(:,k) == -1); 
            pipe2node = find(Ah(:,k) == 1); 
            dfw21{k} = Pipe_H{k}(1,t+1) - Node_H(node2pipe,t+1); % o-------
            dfw22{k} = Pipe_H{k}(end,t+1) - Node_H(pipe2node,t+1); % -------o
        end       
        fw2 = [vertcat(dfw21{:});vertcat(dfw22{:})];

        % Jfw2Hn Jfw2H
        Jfw21Hn = zeros(npipes,nnodes); Jfw22Hn = zeros(npipes,nnodes);
        Pipe_Jfw21H = cell(npipes,1); Pipe_Jfw22H = cell(npipes,1);
        for k = 1:npipes
            Pipe_Jfw21H{k} = zeros(1,M(k)+1);
            Pipe_Jfw22H{k} = zeros(1,M(k)+1);
        end
        for k = 1:npipes
            node2pipe = find(Ah(:,k)==-1); % o-------
            pipe2node = find(Ah(:,k)==1); % -------o
            Pipe_Jfw21H{k}(1,1) = 1;
            Pipe_Jfw22H{k}(1,end) = 1;
            Jfw21Hn(k,node2pipe) = -1;
            Jfw22Hn(k,pipe2node) = -1;
        end
        Jfw2H = [blkdiag(Pipe_Jfw21H{:}); blkdiag(Pipe_Jfw22H{:})];
        Jfw2Hn = [Jfw21Hn;Jfw22Hn];

        %% fw3
        dfw3 = zeros(nnodes,1);
        for k = 1:nnodes
            M_pipe2node = 0; M_node2pipe = 0;
            pipe2node = find(Ah(k,:)==1);
            node2pipe = find(Ah(k,:)==-1);
            for i = 1:length(pipe2node)
                M_pipe2node = M_pipe2node + Pipe_M{pipe2node(i)}(end,t+1);
            end
            for i = 1:length(node2pipe)
                M_node2pipe = M_node2pipe + Pipe_M{node2pipe(i)}(1,t+1);
            end
            dfw3(k) = M_pipe2node - M_node2pipe - Node_M(k,t+1);
        end
        fw3 = dfw3;
        
        % Jfw3Mn Jfw3M
        Jfw3Mn = zeros(nnodes,nnodes);
        Pipe_Jfw3M = cell(npipes,1);
        for k = 1:npipes
            Pipe_Jfw3M{k} = zeros(nnodes,M(k)+1);
        end
        for k = 1:nnodes
            pipe2node = find(Ah(k,:)==1);
            node2pipe = find(Ah(k,:)==-1);
            for i = 1:length(pipe2node)
                Pipe_Jfw3M{pipe2node(i)}(k,end) = 1;
            end
            for i = 1:length(node2pipe)
                Pipe_Jfw3M{node2pipe(i)}(k,1) = -1;
            end
            Jfw3Mn(k,k) = -1;
        end 
        Jfw3M = horzcat(Pipe_Jfw3M{:});
        Jfw3Mn(:,ids_connect) = [];

        %% fw4
        dT = zeros(nnodes,1);
        for k = 1:nnodes
            dT(k) = Node_Ts{k}(t+1) - Node_Tr{k}(t+1);
        end
        % leak
        dfw4Mn = zeros(nnodes,1);
        dfw4Mn(1:nnodes-1) = Node_M(1:nnodes-1,t+1) - Set_Phind(ceil((tau*t)/(6*60))+1,1:nnodes-1)'.*Pbase./C./dT(1:nnodes-1);
        if t < t_leak
            dfw4Mn(nnodes) = Node_M(nnodes,t+1) - 0;
        elseif t >= t_leak
            dfw4Mn(nnodes) = Node_M(nnodes,t+1) - rho*s_leak*sqrt(2*g*Node_H(nnodes,t+1));
        end
        % leak
        dfw4Hn = zeros(length(ids_balance_source),1);
        for i = 1:length(ids_balance_source)
            dfw4Hn(i) = Node_H(ids_balance_source(i),t+1) - (1e-5*Pipe_M{1}(1,t+1)^2 + 1e-2*Pipe_M{1}(1,t+1) + 1000);
        end
        fw4 = [dfw4Mn([ids_unbalance_source,ids_load]); dfw4Hn];

        % Jfw4Mn Jfw4Hn
        JfwMn4_Mn = eye(nnodes,nnodes);
        JfwMn4_Mn([ids_balance_source;ids_connect],:) = []; JfwMn4_Mn(:,ids_connect) = [];
        % leak
        JfwMn4_Hn = zeros(nnodes,nnodes);
        if t < t_leak    
            JfwMn4_Hn(nnodes,nnodes) = 0;
        elseif t >= t_leak
            JfwMn4_Hn(nnodes,nnodes) = -0.5*rho*s_leak*sqrt(2*g)/sqrt(Node_H(nnodes,t+1));
        end
        JfwMn4_Hn([ids_balance_source;ids_connect],:) = [];
        % leak
        JfwHn4_Hn = eye(nnodes,nnodes);
        JfwHn4_Hn([ids_load;ids_connect;ids_unbalance_source],:) = [];
        Jfw4Mn = [JfwMn4_Mn;zeros(length(ids_balance_source),nnodes-nconnects)];
        Jfw4Hn = [JfwMn4_Hn; JfwHn4_Hn];

        d_hydraulic = [fw1;fw2;fw3;fw4];
        J_hydraulic = [zeros(2*N_piece,nnodes-nconnects) Jfw1M zeros(2*N_piece,nnodes) Jfw1H;
                        zeros(2*npipes,nnodes-nconnects+N_piece+npipes) Jfw2Hn Jfw2H;
                        Jfw3Mn Jfw3M zeros(nnodes,N_piece+nnodes+npipes);
                        Jfw4Mn zeros(nnodes-nconnects,N_piece+npipes) Jfw4Hn zeros(nnodes-nconnects,N_piece+npipes)];
        dX_hydraulic = -sparse(J_hydraulic)\d_hydraulic;
        hydraulic_err = max(abs(d_hydraulic));


        delta_Node_M = dX_hydraulic(1:nnodes-nconnects);
        delta_Pipe_M = dX_hydraulic(nnodes-nconnects+1:nnodes-nconnects+N_piece+npipes);
        delta_Node_H = dX_hydraulic(nnodes-nconnects+N_piece+npipes+1:2*nnodes-nconnects+N_piece+npipes);
        delta_Pipe_H = dX_hydraulic(2*nnodes-nconnects+N_piece+npipes+1:2*nnodes-nconnects+2*N_piece+2*npipes);
        
        for k = 1:npipes
            for i = 1:(M(k)+1)
                delta_id = 0 ;
                for i1 = 1:(k-1)
                    delta_id = delta_id + (M(i1)+1);
                end
                delta_id = delta_id + i;
                Pipe_H{k}(i,t+1) = Pipe_H{k}(i,t+1) + delta_Pipe_H(delta_id);
                Pipe_M{k}(i,t+1) = Pipe_M{k}(i,t+1) + delta_Pipe_M(delta_id);
            end
        end
        for k = 1:nnodes
            Node_H(k,t+1) = Node_H(k,t+1) + delta_Node_H(k);
        end

        % ids_source differ in cases
        Node_M(1,t+1) = Node_M(1,t+1) + delta_Node_M(1);
        Node_M(ids_load,t+1) = Node_M(ids_load,t+1) + delta_Node_M(setdiff(1:length(delta_Node_M),1));

        %% DHS
        %% fh1
        dfhs1 = cell(npipes,1);
        dfhr1 = cell(npipes,1);
        for k = 1:npipes
            dfhs1{k} = zeros(M(k),1);
            dfhr1{k} = zeros(M(k),1);
        end 
        for k = 1:npipes
            switch scheme_thermal
                case 1
                    % EIS
                    for i = 1:M(k)
                        dfhs1{k}(i) = Pipe_Ts{k}(i+1,t+1) - Pipe_Ts{k}(i+1,t) + tau*Pipe_M{k}(i+1,t+1)/h/rho/s(k) * (Pipe_Ts{k}(i+1,t+1)-Pipe_Ts{k}(i,t+1)) + tau/(C*rho*s(k)*lamda(k)) * Pipe_Ts{k}(i+1,t+1);
                        dfhr1{k}(i) = Pipe_Tr{k}(i+1,t+1) - Pipe_Tr{k}(i+1,t) + tau*Pipe_M{k}(i+1,t+1)/h/rho/s(k) * (Pipe_Tr{k}(i+1,t+1)-Pipe_Tr{k}(i,t+1)) + tau/(C*rho*s(k)*lamda(k)) * Pipe_Tr{k}(i+1,t+1);
                    end
                case 2
                    % CIS
                    for i = 1:M(k)
                        dfhs1{k}(i) = (CIS_miu1(k)+Pipe_M{k}(i+1,t+1)*CIS_miu2(k)+CIS_miu3)*Pipe_Ts{k}(i+1,t+1) - (CIS_miu1(k)+Pipe_M{k}(i+1,t+1)*CIS_miu2(k)-CIS_miu3)*Pipe_Ts{k}(i,t) - (Pipe_M{k}(i+1,t+1)*CIS_miu2(k)-CIS_miu1(k)-CIS_miu3)* Pipe_Ts{k}(i,t+1) - (CIS_miu1(k)-Pipe_M{k}(i+1,t+1)*CIS_miu2(k)-CIS_miu3)*Pipe_Ts{k}(i+1,t); 
                        dfhr1{k}(i) = (CIS_miu1(k)+Pipe_M{k}(i+1,t+1)*CIS_miu2(k)+CIS_miu3)*Pipe_Tr{k}(i+1,t+1) - (CIS_miu1(k)+Pipe_M{k}(i+1,t+1)*CIS_miu2(k)-CIS_miu3)*Pipe_Tr{k}(i,t) - (Pipe_M{k}(i+1,t+1)*CIS_miu2(k)-CIS_miu1(k)-CIS_miu3)* Pipe_Tr{k}(i,t+1) - (CIS_miu1(k)-Pipe_M{k}(i+1,t+1)*CIS_miu2(k)-CIS_miu3)*Pipe_Ts{k}(i+1,t);
                    end
                case 3
                    % MOC
                    for i = 1:M(k)
                        dfhs1{k}(i) = (2*C*Pipe_M{k}(i,t)*lamda(k)+h) * Pipe_Ts{k}(i+1,t+1) - (2*C*Pipe_M{k}(i,t)*lamda(k)-h) * Pipe_Ts{k}(i,t);
                        dfhr1{k}(i) = (2*C*Pipe_M{k}(i,t)*lamda(k)+h) * Pipe_Tr{k}(i+1,t+1) - (2*C*Pipe_M{k}(i,t)*lamda(k)-h) * Pipe_Tr{k}(i,t);
                    end
            end  
        end
        fhs1 = vertcat(dfhs1{:});
        fhr1 = vertcat(dfhr1{:});
        fh1 = [fhs1;fhr1];

        % Jfh1Ts Jfh1Tr
        Pipe_Jfhs1Ts = cell(npipes,1);
        Pipe_Jfhr1Tr = cell(npipes,1);
        for k = 1:npipes
            Pipe_Jfhs1Ts{k} = zeros(M(k),M(k)+1);
            Pipe_Jfhr1Tr{k} = zeros(M(k),M(k)+1);
        end

        for k = 1:npipes
            switch scheme_thermal
                case 1
                    % EIS
                    for i = 1:M(k)
                        Pipe_Jfhs1Ts{k}(i,i) = -tau*Pipe_M{k}(i+1,t+1)/h/rho/s(k); Pipe_Jfhs1Ts{k}(i,i+1) = 1 + tau*Pipe_M{k}(i+1,t+1)/h/rho/s(k)+tau/(C*rho*s(k)*lamda(k));
                        Pipe_Jfhr1Tr{k}(i,i) = -tau*Pipe_M{k}(i+1,t+1)/h/rho/s(k); Pipe_Jfhr1Tr{k}(i,i+1) = 1 + tau*Pipe_M{k}(i+1,t+1)/h/rho/s(k)+tau/(C*rho*s(k)*lamda(k));
                    end
                case 2
                    % CIS
                    for i = 1:M(k)
                        Pipe_Jfhs1Ts{k}(i,i) = - (Pipe_M{k}(i+1,t+1)*CIS_miu2(k)-CIS_miu1(k)-CIS_miu3); Pipe_Jfhs1Ts{k}(i,i+1) = (CIS_miu1(k)+Pipe_M{k}(i+1,t+1)*CIS_miu2(k)+CIS_miu3);
                        Pipe_Jfhr1Tr{k}(i,i) = - (Pipe_M{k}(i+1,t+1)*CIS_miu2(k)-CIS_miu1(k)-CIS_miu3); Pipe_Jfhr1Tr{k}(i,i+1) = (CIS_miu1(k)+Pipe_M{k}(i+1,t+1)*CIS_miu2(k)+CIS_miu3);
                    end
                case 3
                    % MOC
                    for i = 1:M(k)
                        Pipe_Jfhs1Ts{k}(i,i+1) = (2*C*Pipe_M{k}(i,t)*lamda(k)+h);
                        Pipe_Jfhr1Tr{k}(i,i+1) = (2*C*Pipe_M{k}(i,t)*lamda(k)+h);
                    end
            end
        end
        Jfh1Ts = [blkdiag(Pipe_Jfhs1Ts{:}); zeros(N_piece,N_piece+npipes)];
        Jfh1Tr = [zeros(N_piece,N_piece+npipes); blkdiag(Pipe_Jfhr1Tr{:})];

        %% fh2
        dfhs2 = cell(npipes,1); dfhr2 = cell(npipes,1);
        for k = 1:npipes
            node2pipe = find(Ah(:,k) == -1); % supply
            pipe2node = find(Ah(:,k) == 1); % return
            dfhs2{k} = Pipe_Ts{k}(1,t+1) - Node_Ts{node2pipe}(t+1); % supply
            dfhr2{k} = Pipe_Tr{k}(1,t+1) - Node_Tr{pipe2node}(t+1); % return
        end
        fhs2 = vertcat(dfhs2{:}); fhr2 = vertcat(dfhr2{:});
        fh2 = [fhs2;fhr2];

        % Jft2Tns Jft2Tnr Jft2Ts Jft2Tr
        Pipe_Jfhs2Tns = cell(npipes,1); Pipe_Jfhs2Tnr = cell(npipes,1);
        Pipe_Jfhr2Tns = cell(npipes,1); Pipe_Jfhr2Tnr = cell(npipes,1);
        Pipe_Jfhs2Ts = cell(npipes,1); Pipe_Jfhs2Tr = cell(npipes,1);
        Pipe_Jfhr2Ts = cell(npipes,1); Pipe_Jfhr2Tr = cell(npipes,1);
        for k = 1:npipes
            Pipe_Jfhs2Tns{k} = zeros(1,nnodes);
            Pipe_Jfhs2Tnr{k} = zeros(1,nnodes);
            Pipe_Jfhr2Tns{k} = zeros(1,nnodes);
            Pipe_Jfhr2Tnr{k} = zeros(1,nnodes);
            Pipe_Jfhs2Ts{k} = zeros(1,M(k)+1);
            Pipe_Jfhs2Tr{k} = zeros(1,M(k)+1);
            Pipe_Jfhr2Ts{k} = zeros(1,M(k)+1);
            Pipe_Jfhr2Tr{k} = zeros(1,M(k)+1);
        end

        for k = 1:npipes
            node2pipe = find(Ah(:,k) == -1); % supply
            pipe2node = find(Ah(:,k) == 1); % return
            Pipe_Jfhs2Ts{k}(1) = 1;
            Pipe_Jfhr2Tr{k}(1) = 1;
            Pipe_Jfhs2Tns{k}(node2pipe) = -1;
            Pipe_Jfhr2Tnr{k}(pipe2node) = -1;
        end 

        Jfhs2Tns = vertcat(Pipe_Jfhs2Tns{:}); Jfhr2Tns = vertcat(Pipe_Jfhr2Tns{:}); Jfh2Tns = [Jfhs2Tns;Jfhr2Tns];
        Jfhs2Tnr = vertcat(Pipe_Jfhs2Tnr{:}); Jfhr2Tnr = vertcat(Pipe_Jfhr2Tnr{:}); Jfh2Tnr = [Jfhs2Tnr;Jfhr2Tnr];
        Jfhs2Ts = blkdiag(Pipe_Jfhs2Ts{:}); Jfhr2Ts = blkdiag(Pipe_Jfhr2Ts{:}); Jfh2Ts = [Jfhs2Ts;Jfhr2Ts];
        Jfhs2Tr = blkdiag(Pipe_Jfhs2Tr{:}); Jfhr2Tr = blkdiag(Pipe_Jfhr2Tr{:}); Jfh2Tr = [Jfhs2Tr;Jfhr2Tr];

        %% fh3
        dfh3s = cell(nnodes,1); dfh3r = cell(nnodes,1);

        for k = 1:nnodes
            dfh3s{k} = 0; dfh3r{k} = 0;
        end

        for k = 1:nnodes
            % supply
            if node(k,3) == 1
                pipe2nodes = find(Ah(k,:)==1);
                node2pipes = find(Ah(k,:)==-1);
                for i = 1:length(pipe2nodes)
                    dfh3s{k} = dfh3s{k} + Pipe_M{pipe2nodes(i)}(end,t+1)*Pipe_Ts{pipe2nodes(i)}(end,t+1);
                end
                for i = 1:length(node2pipes)
                    dfh3s{k} = dfh3s{k} - Pipe_M{node2pipes(i)}(1,t+1)*Node_Ts{k}(t+1);
                end
            elseif node(k,3) == 2
                pipe2nodes = find(Ah(k,:)==1);
                node2pipes = find(Ah(k,:)==-1);
                for i = 1:length(pipe2nodes)
                    dfh3s{k} = dfh3s{k} + Pipe_M{pipe2nodes(i)}(end,t+1)*Pipe_Ts{pipe2nodes(i)}(end,t+1);
                end
                for i = 1:length(node2pipes)
                    dfh3s{k} = dfh3s{k} - Pipe_M{node2pipes(i)}(1,t+1)*Node_Ts{k}(t+1);
                end
                dfh3s{k} = dfh3s{k} - Node_M(k,t+1)*Node_Ts{k}(t+1);
            end
            % return
            if node(k,3) == 1
                pipe2noder = find(Ah(k,:)==-1);
                node2piper = find(Ah(k,:)==1);
                for i = 1:length(pipe2noder)
                    dfh3r{k} = dfh3r{k} + Pipe_M{pipe2noder(i)}(end,t+1)*Pipe_Tr{pipe2noder(i)}(end,t+1);
                end
                for i = 1:length(node2piper)
                    dfh3r{k} = dfh3r{k} - Pipe_M{node2piper(i)}(1,t+1)*Node_Tr{k}(t+1);
                end
            elseif node(k,3) == 0
                pipe2noder = find(Ah(k,:)==-1);
                node2piper = find(Ah(k,:)==1);
                for i = 1:length(pipe2noder)
                    dfh3r{k} = dfh3r{k} + Pipe_M{pipe2noder(i)}(end,t+1)*Pipe_Tr{pipe2noder(i)}(end,t+1);
                end
                for i = 1:length(node2piper)
                    dfh3r{k} = dfh3r{k} - Pipe_M{node2piper(i)}(1,t+1)*Node_Tr{k}(t+1);
                end
                % take care
                dfh3r{k} = dfh3r{k} + Node_M(k,t+1)*Node_Tr{k}(t+1);
            end
        end
        fh3s = vertcat(dfh3s{:});
        fh3r = vertcat(dfh3r{:});

        fh3s(ids_source) = [];
        fh3r(ids_load) = [];
        fh3 = [fh3s;fh3r];


        % Jfh3Tns Jfh3Tnr
        Node_Jfhs3Tns = cell(nnodes,1); Node_Jfhr3Tnr = cell(nnodes,1);

        for k = 1:nnodes
            Node_Jfhs3Tns{k} = 0; Node_Jfhr3Tnr{k} = 0;
        end
        for k = 1:nnodes
            if node(k,3) == 0
                Node_Jfhs3Tns{k} = 0;
            elseif node(k,3) == 1
                node2pipes = find(Ah(k,:)==-1);
                for i = 1:length(node2pipes)
                    Node_Jfhs3Tns{k} = Node_Jfhs3Tns{k} - Pipe_M{node2pipes(i)}(1,t+1);
                end
            elseif node(k,3) == 2
                node2pipes = find(Ah(k,:)==-1);
                for i = 1:length(node2pipes)
                    Node_Jfhs3Tns{k} = Node_Jfhs3Tns{k} - Pipe_M{node2pipes(i)}(1,t+1);
                end
                Node_Jfhs3Tns{k} = Node_Jfhs3Tns{k} - Node_M(k,t+1);
            end
        end

        Jfhs3Tns = blkdiag(Node_Jfhs3Tns{:});
        Jfhs3Tns(ids_source,:) = [];

        for k = 1:nnodes
            if node(k,3) == 1
                node2piper = find(Ah(k,:)==1);
                for i = 1:length(node2piper)
                    Node_Jfhr3Tnr{k} = Node_Jfhr3Tnr{k} - Pipe_M{node2piper(i)}(1,t+1);
                end
            elseif node(k,3) == 0
                node2piper = find(Ah(k,:)==1);
                for i = 1:length(node2piper)
                    Node_Jfhr3Tnr{k} = Node_Jfhr3Tnr{k} - Pipe_M{node2piper(i)}(1,t+1);
                end
                % take care
                Node_Jfhr3Tnr{k} = Node_Jfhr3Tnr{k} + Node_M(k,t+1);
            elseif node(k,3) == 2
                Node_Jfhr3Tnr{k} = 0;
            end
        end

        Jfhr3Tnr = blkdiag(Node_Jfhr3Tnr{:});
        Jfhr3Tnr(ids_load,:) = [];

        Jfh3Tns = [Jfhs3Tns;zeros(nsources+nconnects,nnodes)];
        Jfh3Tnr = [zeros(nconnects+nloads,nnodes);Jfhr3Tnr];

        % Jfh3Ts Jfh3Tr
        Pipe_Jfhs3Ts = cell(npipes,1); Pipe_Jfhr3Tr = cell(npipes,1);
        Node_Jfhs3Ts = cell(nnodes,1); Node_Jfhr3Tr = cell(nnodes,1);
        for k = 1:npipes
            Pipe_Jfhs3Ts{k} = zeros(1,M(k)+1);
            Pipe_Jfhr3Tr{k} = zeros(1,M(k)+1);
        end
        for k = 1:nnodes
            if ismember(node(k,3), [1, 2])
                pipe2nodes = find(Ah(k,:)==1);
                for i = 1:length(pipe2nodes)
                    Pipe_Jfhs3Ts{pipe2nodes(i)}(1,end) = Pipe_M{pipe2nodes(i)}(end,t+1);
                end
                Node_Jfhs3Ts{k} = horzcat(Pipe_Jfhs3Ts{:});
            elseif node(k,3) == 0
                Node_Jfhs3Ts{k} = zeros(1,1);
            end
            for kk = 1:npipes
                Pipe_Jfhs3Ts{kk} = zeros(1,M(kk)+1);
                Pipe_Jfhr3Tr{kk} = zeros(1,M(kk)+1);
            end
        end
        for k = 1:nnodes
            if ismember(node(k,3), [0, 1])
                pipe2noder = find(Ah(k,:)==-1);
                for i = 1:length(pipe2noder)
                    Pipe_Jfhr3Tr{pipe2noder(i)}(1,end) = Pipe_M{pipe2noder(i)}(end,t+1);
                end
                Node_Jfhr3Tr{k} = horzcat(Pipe_Jfhr3Tr{:});
            elseif node(k,3) == 2
                Node_Jfhr3Tr{k} = zeros(1,1); 
            end
            for kk = 1:npipes
                Pipe_Jfhs3Ts{kk} = zeros(1,M(kk)+1);
                Pipe_Jfhr3Tr{kk} = zeros(1,M(kk)+1);
            end
        end
        for k = 1:length(ids_source)
            Node_Jfhs3Ts{ids_source(k)} = [];
        end
        Jfhs3Ts = vertcat(Node_Jfhs3Ts{:});
        for k = 1:length(ids_load)
            Node_Jfhr3Tr{ids_load(k)} = [];
        end
        Jfhr3Tr = vertcat(Node_Jfhr3Tr{:});
        Jfh3Ts = [Jfhs3Ts;zeros(nsources+nconnects,N_piece+npipes)];
        Jfh3Tr = [zeros(nconnects+nloads,N_piece+npipes);Jfhr3Tr];

        %% fh4
        dfh4 = zeros(nnodes,1);
        for k = 1:nnodes
            dfh4(k) = C*Node_M(k,t+1)*(Node_Ts{k}(t+1)-Node_Tr{k}(t+1))/Pbase-Node_Phi(k,t+1);
        end
        dfh4(ids_connect,:) = [];
        fh4 = dfh4;

        % Jfh4phin
        Node_Jfh4phin = cell(nnodes,1);
        for k = 1:nnodes
            Node_Jfh4phin{k} = -1;
        end
        Jfh4phin = blkdiag(Node_Jfh4phin{:});
        Jfh4phin(ids_connect,:) = []; Jfh4phin(:,ids_connect) = [];

        % Jfh4Tns Jfh4Tnr
        Node_Jfh4Tns = cell(nnodes,1); Node_Jfh4Tnr = cell(nnodes,1);
        for k = 1:nnodes
            if node(k,3) == 0
                Node_Jfh4Tns{k} = C*Node_M(k,t+1)/Pbase;
                Node_Jfh4Tnr{k} = -C*Node_M(k,t+1)/Pbase;
            elseif node(k,3) == 1
                Node_Jfh4Tns{k} = 0;    
                Node_Jfh4Tnr{k} = 0;
            elseif node(k,3) == 2
                Node_Jfh4Tns{k} = C*Node_M(k,t+1)/Pbase;
                Node_Jfh4Tnr{k} = -C*Node_M(k,t+1)/Pbase;
            end
        end
        Jfh4Tns = blkdiag(Node_Jfh4Tns{:});
        Jfh4Tnr = blkdiag(Node_Jfh4Tnr{:});
        Jfh4Tns(ids_connect,:) = [];
        Jfh4Tnr(ids_connect,:) = [];

        %% fh5
        dfhTns5 = zeros(length(ids_source),1);
        dfhTnr5 = zeros(length(ids_load),1);
        for i = 1:length(ids_source)
            dfhTns5(i) = Node_Ts{ids_source(i)}(t+1) - Set_Tsnd(ceil((tau*t)/(6*60))+1,i); 
        end
        for i = 1:length(ids_load)
            dfhTnr5(i) = Node_Tr{ids_load(i)}(t+1) - Set_Trnd(ceil((tau*t)/(6*60))+1,i); 
        end
        fh5 = [dfhTns5;dfhTnr5];

        % Jfh5
        JfhTns5_Tns = eye(nnodes,nnodes);
        JfhTns5_Tns([ids_load;ids_connect],:) = []; 
        JfhTnr5_Tnr = eye(nnodes,nnodes);
        JfhTnr5_Tnr([ids_source;ids_connect],:) = [];
        Jfh5Tns = [JfhTns5_Tns;zeros(nloads,nnodes)];
        Jfh5Tnr = [zeros(nsources,nnodes);JfhTnr5_Tnr];

        d_thermal = [fh1;fh2;fh3;fh4;fh5];
        J_thermal = [zeros(2*N_piece,3*nnodes-nconnects) Jfh1Ts Jfh1Tr;
                    zeros(2*npipes,nnodes-nconnects) Jfh2Tns Jfh2Tnr Jfh2Ts Jfh2Tr;            
                    zeros(nnodes+nconnects,nnodes-nconnects) Jfh3Tns Jfh3Tnr Jfh3Ts Jfh3Tr;
                    Jfh4phin Jfh4Tns Jfh4Tnr zeros(nnodes-nconnects,2*N_piece+2*npipes);
                    zeros(nnodes-nconnects,nnodes-nconnects) Jfh5Tns Jfh5Tnr zeros(nnodes-nconnects,2*N_piece+2*npipes)];
        dX_thermal = -sparse(J_thermal)\d_thermal;
        thermal_err = max(abs(d_thermal));

        delta_Node_Phi = dX_thermal(1:nsources+nloads);
        delta_Node_Ts = dX_thermal(nsources+nloads+1:nnodes+nsources+nloads);
        delta_Node_Tr = dX_thermal(nnodes+nsources+nloads+1:2*nnodes+nsources+nloads);
        delta_Pipe_Ts = dX_thermal(2*nnodes+nsources+nloads+1:2*nnodes+nsources+nloads+N_piece+npipes);
        delta_Pipe_Tr = dX_thermal(2*nnodes+nsources+nloads+N_piece+npipes+1:2*nnodes+nsources+nloads+2*N_piece+2*npipes);

        % ids_source differ in cases
        Node_Phi(1,t+1) = Node_Phi(1,t+1) + delta_Node_Phi(1);
        Node_Phi(ids_load,t+1) = Node_Phi(ids_load,t+1) + delta_Node_Phi(setdiff(1:length(delta_Node_Phi),1));

        for k = 1:nnodes
            Node_Ts{k}(t+1) = Node_Ts{k}(t+1) + delta_Node_Ts(k);
            Node_Tr{k}(t+1) = Node_Tr{k}(t+1) + delta_Node_Tr(k);
        end
        for k = 1:npipes
            for i = 1:(M(k)+1)
                delta_id = 0;
                for i1 = 1:(k-1)
                    delta_id = delta_id + (M(i1)+1);
                end
                delta_id = delta_id + i;
                Pipe_Ts{k}(i,t+1) = Pipe_Ts{k}(i,t+1) + delta_Pipe_Ts(delta_id);
                Pipe_Tr{k}(i,t+1) = Pipe_Tr{k}(i,t+1) + delta_Pipe_Tr(delta_id);
            end
        end
    end
    %% CHP0 heat slack node
    Cm0 = 1.3;
    Phi_chp0_hslack = Node_Phi(1,t+1);
    P_chp0_hslack = Phi_chp0_hslack/Cm0;

    %% EPS
    [baseMVA,bus,gen,branch,success,et] = runpf(EPSdata);
    U = bus(:,8); cita = bus(:,9); S = zeros(length(branch(:,1)));
    for k = 1:length(branch(:,1))
        S(branch(k,1),branch(k,2)) = abs(branch(k,14)+1i*branch(k,15));
        S(branch(k,2),branch(k,1)) = abs(branch(k,16)+1i*branch(k,17));
    end
    nbus = length(bus(:,1));

    %% record power
    for i = 1:nbus
        Ut{i}(t+1) = U(i);
        citat{i}(t+1) = cita(i);
    end
    St{t+1} = S;
    P_hslack(t+1) = P_chp0_hslack; 
    Phi_hslack(t+1) = Phi_chp0_hslack;
    P_eslack(t+1) = gen(1,2);

end

elapsedTime = toc; % End timer and get elapsed time
fprintf('Elapsed time: %.2f seconds\n', elapsedTime);

%% Fig
t = 2:N+1;
figure(1);
subplot(2,1,1);
for i = 1:nnodes
    plot(t,Node_M(i,t));hold on;
end
title('NodeM-t'); xlabel('t'); ylabel('M(kg/s)');

subplot(2,1,2);
for i = 1:nnodes
    plot(t,Node_H(i,t));hold on;
end
title('NodeH-t'); xlabel('t'); ylabel('H(m)');

figure(2);
subplot(2,1,1);
for i = 1:nnodes
    plot(t,Node_Ts{i}(t));hold on;
end
title('NodeTs-t'); xlabel('t'); ylabel('Ts(C)');

subplot(2,1,2);
for i = 1:nnodes
    plot(t,Node_Tr{i}(t));hold on;
end
title('NodeTr-t'); xlabel('t'); ylabel('Tr(C)');

figure(3);
subplot(2,1,1);
plot(t,P_hslack(t));hold on;
plot(t,P_eslack(t));hold on;
title('CHP P-t'); xlabel('t'); ylabel('P(MW)');

subplot(2,1,2);
plot(t,Phi_hslack(t));hold on;
title('CHP Phi-t'); xlabel('t'); ylabel('Phi(MW)');

figure(4);
subplot(2,1,1);
for i = 1:nbus
    plot(t,Ut{i}(t));hold on;
end
title('U-t'); xlabel('t'); ylabel('U(V)');

subplot(2,1,2);
for i = 1:nbus
    plot(t,citat{i}(t));hold on;
end
title('cita-t'); xlabel('t'); ylabel('cita(degree)');

save('Exp6\HTS_IEHS\Mn.mat', 'Node_M');
save('Exp6\HTS_IEHS\Hn.mat', 'Node_H');
save('Exp6\HTS_IEHS\Phin.mat', 'Node_Phi');
save('Exp6\HTS_IEHS\Tsn.mat', 'Node_Ts');
save('Exp6\HTS_IEHS\Trn.mat', 'Node_Tr');
save('Exp6\HTS_IEHS\Mp.mat', 'Pipe_M');
save('Exp6\HTS_IEHS\Hp.mat', 'Pipe_H');
save('Exp6\HTS_IEHS\Tsp.mat', 'Pipe_Ts');
save('Exp6\HTS_IEHS\Trp.mat', 'Pipe_Tr');
save('Exp6\HTS_IEHS\P_hslack.mat', 'P_hslack');
save('Exp6\HTS_IEHS\Phi_hslack.mat', 'Phi_hslack');
save('Exp6\HTS_IEHS\Ut.mat', 'Ut');
save('Exp6\HTS_IEHS\citat.mat', 'citat');

