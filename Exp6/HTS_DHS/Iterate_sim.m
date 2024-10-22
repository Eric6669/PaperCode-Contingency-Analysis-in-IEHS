% /*
%  * @Descripttion: 
%  * @version: 
%  * @Author: Ke Wang
%  * @Date: 2024-10-22 14:54:17
%  * @LastEditors: Ke Wang
%  * @LastEditTime: 2024-10-22 14:54:41
%  */
clear;clc;close all;
DHSdata;Init_data;
fprintf(' ======================================== \n');
fprintf(' 1. Euler Implicit scheme\n 2. Central Implicit scheme\n 3. Method of characteristics scheme\n');
scheme = input('Selected Scheme:\n');
fprintf(' ======================================== \n');

for t = 1:N
    %% HSS + DHS
    hydraulic_err = 1; thermal_err = 1;
    while hydraulic_err > 1e-3 || thermal_err > 1e-3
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
            switch scheme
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
            switch scheme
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
        dfw4Mn = Node_M(:,t+1) - Set_Phind(ceil((tau*t)/(6*60))+1,1:nnodes)'.*Pbase./C./dT;
        dfw4Hn = zeros(length(ids_balance_source),1);
        for i = 1:length(ids_balance_source)
            dfw4Hn(i) = Node_H(ids_balance_source(i),t+1) - Set_Hnd(ceil((tau*t)/(6*60))+1,i);
        end
        fw4 = [dfw4Mn([ids_unbalance_source,ids_load]); dfw4Hn];

        % Jfw4Mn Jfw4Hn
        JfwMn4_Mn = eye(nnodes,nnodes);
        JfwMn4_Mn([ids_balance_source;ids_connect],:) = []; JfwMn4_Mn(:,ids_connect) = [];
        JfwHn4_Hn = eye(nnodes,nnodes);
        JfwHn4_Hn([ids_load;ids_connect;ids_unbalance_source],:) = [];
        Jfw4Mn = [JfwMn4_Mn;zeros(length(ids_balance_source),nnodes-nconnects)];
        Jfw4Hn = [zeros(nnodes-nconnects-length(ids_balance_source),nnodes); JfwHn4_Hn];

        d_hydraulic = [fw1;fw2;fw3;fw4];
        J_hydraulic = [zeros(2*N_piece,nnodes-nconnects) Jfw1M zeros(2*N_piece,nnodes) Jfw1H;
                        zeros(2*npipes,nnodes-nconnects+N_piece+npipes) Jfw2Hn Jfw2H;
                        Jfw3Mn Jfw3M zeros(nnodes,N_piece+nnodes+npipes);
                        Jfw4Mn zeros(nnodes-nconnects,N_piece+npipes) Jfw4Hn zeros(nnodes-nconnects,N_piece+npipes)];
        delta_X_hydraulic = -J_hydraulic\d_hydraulic;
        hydraulic_err = max(abs(d_hydraulic));


        %% DHS



    end
end



