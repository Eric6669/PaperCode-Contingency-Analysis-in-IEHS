clear;clc;close all;
global HS_contingency_list EPS_contingency_list P_CHP2 x_leak t eload_rate; %#ok<GVMIS>
EPS_contingency_list = 0; 
HS_contingency_list = 5; t_leak1 = 659; t_leak2 = 661; x_leak = 500; d_leak = 0.08; s_leak = pi*d_leak*d_leak/4;
% HS_contingency_list = 5; t_leak1 = 159; t_leak2 = 161; x_leak = 500; d_leak = 0.08; s_leak = pi*d_leak*d_leak/4;
DHSdata;Init_leak;
fprintf(' ======================================== \n');
fprintf(' 1. Euler Implicit scheme\n 2. Central Implicit scheme\n 3. Method of characteristics scheme\n 4. First-order upwind scheme\n');
scheme_hydraulic = input('Selected Hydraulic Scheme:\n');
scheme_thermal = input('Selected Thermal Scheme:\n');
fprintf(' ======================================== \n');

%% CHP1
Phi_CHP1_0 = 47; Cm1 = 1.1;

%% Calculation
tic
Fig9_1 = zeros(100,100);
Fig9_2 = zeros(100,100);
Fig9_3 = zeros(100,100);
Fig9_4 = zeros(100,100);
for eload_rate = 1
    for hload_rate = 1
        for t = 1:N
            Phi_CHP1_err = 1;
            while Phi_CHP1_err > 1e-3
                %% HTS + DHS
                thermal_err = 1;
                while thermal_err > 1e-3
                    %% Numerical methods parameters
                    Kf = 0.008*ones(npipes,1);
                    CIS_miu1 = 2*C.*rho.*s.*h.*lamda;
                    CIS_miu2 = 2*C.*tau.*lamda;
                    CIS_miu3 = tau*h;
        
                    MOC_beta1 = a./rho./g./s;
                    MOC_beta2 = a.*Kf.*tau./(2*rho.*rho.*g.*s.*s.*D);
                    %% fh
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
                                    dfhs1{k}(i) = Pipe_Ts{k}(i+1,t+1) - Pipe_Ts{k}(i+1,t) + tau*Pipe_Ms{k}(i+1,t+1)/h/rho/s(k) * (Pipe_Ts{k}(i+1,t+1)-Pipe_Ts{k}(i,t+1)) + tau/(C*rho*s(k)*lamda(k)) * Pipe_Ts{k}(i+1,t+1);
                                    dfhr1{k}(i) = Pipe_Tr{k}(i+1,t+1) - Pipe_Tr{k}(i+1,t) + tau*Pipe_Mr{k}(i+1,t+1)/h/rho/s(k) * (Pipe_Tr{k}(i+1,t+1)-Pipe_Tr{k}(i,t+1)) + tau/(C*rho*s(k)*lamda(k)) * Pipe_Tr{k}(i+1,t+1);
                                end
                            case 2
                                % CIS
                                for i = 1:M(k)
                                    dfhs1{k}(i) = (CIS_miu1(k)+Pipe_Ms{k}(i+1,t+1)*CIS_miu2(k)+CIS_miu3)*Pipe_Ts{k}(i+1,t+1) - (CIS_miu1(k)+Pipe_Ms{k}(i+1,t+1)*CIS_miu2(k)-CIS_miu3)*Pipe_Ts{k}(i,t) - (Pipe_Ms{k}(i+1,t+1)*CIS_miu2(k)-CIS_miu1(k)-CIS_miu3)* Pipe_Ts{k}(i,t+1) - (CIS_miu1(k)-Pipe_Ms{k}(i+1,t+1)*CIS_miu2(k)-CIS_miu3)*Pipe_Ts{k}(i+1,t); 
                                    dfhr1{k}(i) = (CIS_miu1(k)+Pipe_Mr{k}(i+1,t+1)*CIS_miu2(k)+CIS_miu3)*Pipe_Tr{k}(i+1,t+1) - (CIS_miu1(k)+Pipe_Mr{k}(i+1,t+1)*CIS_miu2(k)-CIS_miu3)*Pipe_Tr{k}(i,t) - (Pipe_Mr{k}(i+1,t+1)*CIS_miu2(k)-CIS_miu1(k)-CIS_miu3)* Pipe_Tr{k}(i,t+1) - (CIS_miu1(k)-Pipe_Mr{k}(i+1,t+1)*CIS_miu2(k)-CIS_miu3)*Pipe_Ts{k}(i+1,t);
                                end
                            case 3
                                % MOC
                                for i = 1:M(k)
                                    dfhs1{k}(i) = (2*C*Pipe_Ms{k}(i,t)*lamda(k)+h) * Pipe_Ts{k}(i+1,t+1) - (2*C*Pipe_Ms{k}(i,t)*lamda(k)-h) * Pipe_Ts{k}(i,t);
                                    dfhr1{k}(i) = (2*C*Pipe_Mr{k}(i,t)*lamda(k)+h) * Pipe_Tr{k}(i+1,t+1) - (2*C*Pipe_Mr{k}(i,t)*lamda(k)-h) * Pipe_Tr{k}(i,t);
                                end
                            case 4
                                % FUS
                                for i = 1:M(k)
                                    dfhs1{k}(i) = Pipe_Ts{k}(i+1,t+1) - Pipe_Ts{k}(i+1,t) + tau*Pipe_Ms{k}(i,t)/rho/s(k)/h * (Pipe_Ts{k}(i+1,t) - Pipe_Ts{k}(i,t)) + tau/C/rho/s(k)/lamda(k) * Pipe_Ts{k}(i+1,t);
                                    dfhr1{k}(i) = Pipe_Tr{k}(i+1,t+1) - Pipe_Tr{k}(i+1,t) + tau*Pipe_Mr{k}(i,t)/rho/s(k)/h * (Pipe_Tr{k}(i+1,t) - Pipe_Tr{k}(i,t)) + tau/C/rho/s(k)/lamda(k) * Pipe_Tr{k}(i+1,t);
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
                                    Pipe_Jfhs1Ts{k}(i,i) = -tau*Pipe_Ms{k}(i+1,t+1)/h/rho/s(k); Pipe_Jfhs1Ts{k}(i,i+1) = 1 + tau*Pipe_Ms{k}(i+1,t+1)/h/rho/s(k)+tau/(C*rho*s(k)*lamda(k));
                                    Pipe_Jfhr1Tr{k}(i,i) = -tau*Pipe_Mr{k}(i+1,t+1)/h/rho/s(k); Pipe_Jfhr1Tr{k}(i,i+1) = 1 + tau*Pipe_Mr{k}(i+1,t+1)/h/rho/s(k)+tau/(C*rho*s(k)*lamda(k));
                                end
                            case 2
                                % CIS
                                for i = 1:M(k)
                                    Pipe_Jfhs1Ts{k}(i,i) = - (Pipe_Ms{k}(i+1,t+1)*CIS_miu2(k)-CIS_miu1(k)-CIS_miu3); Pipe_Jfhs1Ts{k}(i,i+1) = (CIS_miu1(k)+Pipe_Ms{k}(i+1,t+1)*CIS_miu2(k)+CIS_miu3);
                                    Pipe_Jfhr1Tr{k}(i,i) = - (Pipe_Mr{k}(i+1,t+1)*CIS_miu2(k)-CIS_miu1(k)-CIS_miu3); Pipe_Jfhr1Tr{k}(i,i+1) = (CIS_miu1(k)+Pipe_Mr{k}(i+1,t+1)*CIS_miu2(k)+CIS_miu3);
                                end
                            case 3
                                % MOC
                                for i = 1:M(k)
                                    Pipe_Jfhs1Ts{k}(i,i+1) = (2*C*Pipe_Ms{k}(i,t)*lamda(k)+h);
                                    Pipe_Jfhr1Tr{k}(i,i+1) = (2*C*Pipe_Mr{k}(i,t)*lamda(k)+h);
                                end
                            case 4
                                % FUS
                                for i = 1:M(k)
                                    Pipe_Jfhs1Ts{k}(i,i+1) = 1;
                                    Pipe_Jfhr1Tr{k}(i,i+1) = 1;
                                end
                        end
                    end
                    Jfh1Ts = [blkdiag(Pipe_Jfhs1Ts{:}); zeros(N_piece,N_piece+npipes)];
                    Jfh1Tr = [zeros(N_piece,N_piece+npipes); blkdiag(Pipe_Jfhr1Tr{:})];
        
                    % Jfh1M
                    Pipe_Jfhs1Ms = cell(npipes,1); 
                    Pipe_Jfhr1Mr = cell(npipes,1);
                    for k = 1:npipes
                        Pipe_Jfhs1Ms{k} = zeros(M(k),M(k)+1);
                        Pipe_Jfhr1Mr{k} = zeros(M(k),M(k)+1);
                    end
                    for k = 1:npipes
                        for i = 1:M(k)
                            switch scheme_thermal
                                case 1
                                    % EIS
                                    Pipe_Jfhs1Ms{k}(i,i+1) = tau/(rho*s(k)*h)*Pipe_Ts{k}(i+1,t+1) - tau/(rho*s(k)*h)*Pipe_Ts{k}(i,t+1);
                                    Pipe_Jfhr1Mr{k}(i,i+1) = tau/(rho*s(k)*h)*Pipe_Tr{k}(i+1,t+1) - tau/(rho*s(k)*h)*Pipe_Tr{k}(i,t+1);
                                case 2
                                    % CIS
                                    Pipe_Jfhs1Ms{k}(i,i+1) = 2*tau*C*lamda(k)*(Pipe_Ts{k}(i+1,t+1) - Pipe_Ts{k}(i,t) - Pipe_Ts{k}(i,t+1) + Pipe_Ts{k}(i+1,t));
                                    Pipe_Jfhr1Mr{k}(i,i+1) = 2*tau*C*lamda(k)*(Pipe_Tr{k}(i+1,t+1) - Pipe_Tr{k}(i,t) - Pipe_Tr{k}(i,t+1) + Pipe_Tr{k}(i+1,t));
                                case 3
                                    % MOC
                                    Pipe_Jfhs1Ms{k} = zeros(M(k),M(k)+1);
                                    Pipe_Jfhr1Mr{k} = zeros(M(k),M(k)+1);
                                case 4
                                    % FUS
                                    Pipe_Jfhs1Ms{k} = zeros(M(k),M(k)+1);
                                    Pipe_Jfhr1Mr{k} = zeros(M(k),M(k)+1);
                            end
                        end
                    end
                    Jfh1Ms = [blkdiag(Pipe_Jfhs1Ms{:}); zeros(N_piece,N_piece+npipes)]; 
                    Jfh1Mr = [zeros(N_piece,N_piece+npipes); blkdiag(Pipe_Jfhr1Mr{:})]; 
                    
                    %% fh2
                    dfhs2 = cell(npipes,1); dfhr2 = cell(npipes,1);
                    for k = 1:npipes
                        if k == npipes-1
                            node2pipe = find(Ahs(:,k) == -1); % supply
                            pipe2node = find(Ahr(:,k) == 1); % return
                            dfhs2{k} = Pipe_Ts{k}(1,t+1) - Node_Ts{node2pipe}(t+1); % supply
                            dfhr2{k} = Pipe_Tr{k}(1,t+1) - Pipe_Tr{npipes}(end,t+1); % return
                        else
                            node2pipe = find(Ah(:,k) == -1); % supply
                            pipe2node = find(Ah(:,k) == 1); % return
                            dfhs2{k} = Pipe_Ts{k}(1,t+1) - Node_Ts{node2pipe}(t+1); % supply
                            dfhr2{k} = Pipe_Tr{k}(1,t+1) - Node_Tr{pipe2node}(t+1); % return
                        end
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
                        if k == npipes-1
                            node2pipe = find(Ahs(:,k) == -1); % supply
                            pipe2node = find(Ahr(:,k) == 1); % return
                            Pipe_Jfhs2Ts{k}(1) = 1;
                            Pipe_Jfhr2Tr{k}(1) = 1;
                            Pipe_Jfhs2Tns{k}(node2pipe) = -1;
                            Pipe_Jfhr2Tr{npipes}(end) = -1;
                        else
                            node2pipe = find(Ah(:,k) == -1); % supply
                            pipe2node = find(Ah(:,k) == 1); % return
                            Pipe_Jfhs2Ts{k}(1) = 1;
                            Pipe_Jfhr2Tr{k}(1) = 1;
                            Pipe_Jfhs2Tns{k}(node2pipe) = -1;
                            Pipe_Jfhr2Tnr{k}(pipe2node) = -1;
                        end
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
                            pipe2nodes = find(Ahs(k,:)==1);
                            node2pipes = find(Ahs(k,:)==-1);
                            for i = 1:length(pipe2nodes)
                                dfh3s{k} = dfh3s{k} + Pipe_Ms{pipe2nodes(i)}(end,t+1)*Pipe_Ts{pipe2nodes(i)}(end,t+1);
                            end
                            for i = 1:length(node2pipes)
                                dfh3s{k} = dfh3s{k} - Pipe_Ms{node2pipes(i)}(1,t+1)*Node_Ts{k}(t+1);
                            end
                        elseif node(k,3) == 2
                            pipe2nodes = find(Ahs(k,:)==1);
                            node2pipes = find(Ahs(k,:)==-1);
                            for i = 1:length(pipe2nodes)
                                dfh3s{k} = dfh3s{k} + Pipe_Ms{pipe2nodes(i)}(end,t+1)*Pipe_Ts{pipe2nodes(i)}(end,t+1);
                            end
                            for i = 1:length(node2pipes)
                                dfh3s{k} = dfh3s{k} - Pipe_Ms{node2pipes(i)}(1,t+1)*Node_Ts{k}(t+1);
                            end
                            dfh3s{k} = dfh3s{k} - Node_M(k,t+1)*Node_Ts{k}(t+1);
                        end
                        % return
                        if node(k,3) == 1
                            pipe2noder = find(Ahr(k,:)==-1);
                            node2piper = find(Ahr(k,:)==1);
                            for i = 1:length(pipe2noder)
                                dfh3r{k} = dfh3r{k} + Pipe_Mr{pipe2noder(i)}(end,t+1)*Pipe_Tr{pipe2noder(i)}(end,t+1);
                            end
                            for i = 1:length(node2piper)
                                dfh3r{k} = dfh3r{k} - Pipe_Mr{node2piper(i)}(1,t+1)*Node_Tr{k}(t+1);
                            end
                        elseif node(k,3) == 0
                            pipe2noder = find(Ahr(k,:)==-1);
                            node2piper = find(Ahr(k,:)==1);
                            for i = 1:length(pipe2noder)
                                dfh3r{k} = dfh3r{k} + Pipe_Mr{pipe2noder(i)}(end,t+1)*Pipe_Tr{pipe2noder(i)}(end,t+1);
                            end
                            for i = 1:length(node2piper)
                                dfh3r{k} = dfh3r{k} - Pipe_Mr{node2piper(i)}(1,t+1)*Node_Tr{k}(t+1);
                            end
                            % ----------------------- take care --------------------- %
                            dfh3r{k} = dfh3r{k} - Node_M(k,t+1)*Node_Tr{k}(t+1);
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
                            node2pipes = find(Ahs(k,:)==-1);
                            for i = 1:length(node2pipes)
                                Node_Jfhs3Tns{k} = Node_Jfhs3Tns{k} - Pipe_Ms{node2pipes(i)}(1,t+1);
                            end
                        elseif node(k,3) == 2
                            node2pipes = find(Ahs(k,:)==-1);
                            for i = 1:length(node2pipes)
                                Node_Jfhs3Tns{k} = Node_Jfhs3Tns{k} - Pipe_Ms{node2pipes(i)}(1,t+1);
                            end
                            Node_Jfhs3Tns{k} = Node_Jfhs3Tns{k} - Node_M(k,t+1);
                        end
                    end
        
                    Jfhs3Tns = blkdiag(Node_Jfhs3Tns{:});
                    Jfhs3Tns(ids_source,:) = [];
        
                    for k = 1:nnodes
                        if node(k,3) == 1
                            node2piper = find(Ahr(k,:)==1);
                            for i = 1:length(node2piper)
                                Node_Jfhr3Tnr{k} = Node_Jfhr3Tnr{k} - Pipe_Mr{node2piper(i)}(1,t+1);
                            end
                        elseif node(k,3) == 0
                            node2piper = find(Ahr(k,:)==1);
                            for i = 1:length(node2piper)
                                Node_Jfhr3Tnr{k} = Node_Jfhr3Tnr{k} - Pipe_Mr{node2piper(i)}(1,t+1);
                            end
                            % ----------------------- take care --------------------- %
                            Node_Jfhr3Tnr{k} = Node_Jfhr3Tnr{k} - Node_M(k,t+1);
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
                            pipe2nodes = find(Ahs(k,:)==1);
                            for i = 1:length(pipe2nodes)
                                Pipe_Jfhs3Ts{pipe2nodes(i)}(1,end) = Pipe_Ms{pipe2nodes(i)}(end,t+1);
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
                            pipe2noder = find(Ahr(k,:)==-1);
                            for i = 1:length(pipe2noder)
                                Pipe_Jfhr3Tr{pipe2noder(i)}(1,end) = Pipe_Mr{pipe2noder(i)}(end,t+1);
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
        
                    % Jfh3Mn
                    Jfhs3Mn = zeros(nnodes,nnodes); Jfhr3Mn = zeros(nnodes,nnodes);
        
                    for k = 1:nnodes
                        % supply
                        if node(k,3) == 2
                            Jfhs3Mn(k,k) = -Node_Ts{k}(t+1);
                        end
                        % return
                        if node(k,3) == 0
                            Jfhr3Mn(k,k) = -Node_Tr{k}(t+1);
                        end
                    end
                    Jfhs3Mn(ids_source,:) = []; Jfhs3Mn(:,ids_connect) = [];
                    Jfhr3Mn(ids_load,:) = []; Jfhr3Mn(:,ids_connect) = [];
                    Jfh3Mn = [Jfhs3Mn; Jfhr3Mn];
        
        
                    % Jfhs3Ms Jfhr3Mr
                    Pipe_Jfhs3Ms = cell(npipes,1); Pipe_Jfhr3Mr = cell(npipes,1);
                    Node_Jfhs3Ms = cell(nnodes,1); Node_Jfhr3Mr = cell(nnodes,1);
                    for k = 1:npipes
                        Pipe_Jfhs3Ms{k} = zeros(1,M(k)+1);
                        Pipe_Jfhr3Mr{k} = zeros(1,M(k)+1);
                    end
                    for k = 1:nnodes
                        if ismember(node(k,3), [1, 2])
                            pipe2nodes = find(Ahs(k,:)==1);
                            node2pipes = find(Ahs(k,:)==-1);
                            for i = 1:length(pipe2nodes)
                                Pipe_Jfhs3Ms{pipe2nodes(i)}(1,end) = Pipe_Ts{pipe2nodes(i)}(end,t+1);
                            end
                            for i = 1:length(node2pipes)
                                Pipe_Jfhs3Ms{node2pipes(i)}(1,1) = - Node_Ts{k}(t+1);
                            end
                            Node_Jfhs3Ms{k} = horzcat(Pipe_Jfhs3Ms{:});
                        elseif node(k,3) == 0
                            Node_Jfhs3Ms{k} = zeros(1,1);
                        end
                        for kk = 1:npipes
                            Pipe_Jfhs3Ms{kk} = zeros(1,M(kk)+1);
                            Pipe_Jfhr3Mr{kk} = zeros(1,M(kk)+1);
                        end
                    end
        
                    for k = 1:nnodes
                        if ismember(node(k,3), [0, 1])
                            pipe2noder = find(Ahr(k,:)==-1);
                            node2piper = find(Ahr(k,:)==1);
                            for i = 1:length(pipe2noder)
                                Pipe_Jfhr3Mr{pipe2noder(i)}(1,end) = Pipe_Tr{pipe2noder(i)}(end,t+1);
                            end
                            for i = 1:length(node2piper)
                                Pipe_Jfhr3Mr{node2piper(i)}(1,1) = - Node_Tr{k}(t+1);
                            end
                            Node_Jfhr3Mr{k} = horzcat(Pipe_Jfhr3Mr{:});
                        elseif node(k,3) == 2
                            Node_Jfhr3Mr{k} = zeros(1,1); 
                        end
                        for kk = 1:npipes
                            Pipe_Jfhs3Ms{kk} = zeros(1,M(kk)+1);
                            Pipe_Jfhr3Mr{kk} = zeros(1,M(kk)+1);
                        end
                    end
                    for k = 1:length(ids_source)
                        Node_Jfhs3Ms{ids_source(k)} = [];
                    end
                    Jfhs3Ms = vertcat(Node_Jfhs3Ms{:});
                    for k = 1:length(ids_load)
                        Node_Jfhr3Mr{ids_load(k)} = [];
                    end
                    Jfhr3Mr = vertcat(Node_Jfhr3Mr{:});
                    Jfh3Ms = [Jfhs3Ms;zeros(nsources+nconnects,N_piece+npipes)];
                    Jfh3Mr = [zeros(nconnects+nloads,N_piece+npipes);Jfhr3Mr];
                    
        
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
        
                    % Jfh4Mn
                    Jfh4Mn = zeros(nnodes,nnodes);
                    for k = 1:nnodes
                        Jfh4Mn(k,k) = C*(Node_Ts{k}(t+1)-Node_Tr{k}(t+1))/Pbase;
                    end
                    Jfh4Mn(ids_connect,:) = []; Jfh4Mn(:,ids_connect) = [];
        
                    %% fh5
                    dfh51 = cell(npipes,1); dfh52 = cell(npipes,1);
                    dfh53 = cell(npipes,1); dfh54 = cell(npipes,1);
                    for k = 1:npipes
                        dfh51{k} = zeros(M(k),1);
                        dfh52{k} = zeros(M(k),1);
                        dfh53{k} = zeros(M(k),1);
                        dfh54{k} = zeros(M(k),1);
                    end
                    for k = 1:npipes
                        switch scheme_hydraulic
                            case 1
                                % EIS
                                for i = 1:M(k)
                                    dfh51{k}(i) = (Pipe_Hs{k}(i+1,t+1)-Pipe_Hs{k}(i+1,t))/tau + (Pipe_Ms{k}(i+1,t+1)-Pipe_Ms{k}(i,t+1))/h*a*a/rho/g/s(k);
                                    dfh52{k}(i) = (Pipe_Hs{k}(i+1,t+1)-Pipe_Hs{k}(i,t+1))*g/h + (Pipe_Ms{k}(i+1,t+1)-Pipe_Ms{k}(i+1,t))/rho/s(k)/tau + Pipe_Ms{k}(i+1,t+1)*Pipe_Ms{k}(i+1,t+1)*Kf(k)/2/D(k)/rho/rho/s(k)/s(k);
                                    dfh53{k}(i) = (Pipe_Hr{k}(i+1,t+1)-Pipe_Hr{k}(i+1,t))/tau + (Pipe_Mr{k}(i+1,t+1)-Pipe_Mr{k}(i,t+1))/h*a*a/rho/g/s(k);
                                    dfh54{k}(i) = (Pipe_Hr{k}(i+1,t+1)-Pipe_Hr{k}(i,t+1))*g/h + (Pipe_Mr{k}(i+1,t+1)-Pipe_Mr{k}(i+1,t))/rho/s(k)/tau + Pipe_Mr{k}(i+1,t+1)*Pipe_Mr{k}(i+1,t+1)*Kf(k)/2/D(k)/rho/rho/s(k)/s(k);
                                end
                            case 2
                                % CIS
                                for i = 1:M(k)
                                    dfh51{k}(i) = (Pipe_Hs{k}(i,t+1)-Pipe_Hs{k}(i,t)+Pipe_Hs{k}(i+1,t+1)-Pipe_Hs{k}(i+1,t))/tau + (Pipe_Ms{k}(i+1,t)-Pipe_Ms{k}(i,t)+Pipe_Ms{k}(i+1,t+1)-Pipe_Ms{k}(i,t+1))/h*a*a/rho/g/s(k);
                                    dfh52{k}(i) = (Pipe_Hs{k}(i+1,t)-Pipe_Hs{k}(i,t)+Pipe_Hs{k}(i+1,t+1)-Pipe_Hs{k}(i,t+1))*g/h + (Pipe_Ms{k}(i+1,t+1)-Pipe_Ms{k}(i+1,t)+Pipe_Ms{k}(i,t+1)-Pipe_Ms{k}(i,t))/tau/rho/s(k) + (Pipe_Ms{k}(i,t)^2+Pipe_Ms{k}(i,t+1)^2+Pipe_Ms{k}(i+1,t)^2+Pipe_Ms{k}(i+1,t+1)^2)/4*Kf(k)/D(k)/rho/rho/s(k)/s(k);  
                                    dfh53{k}(i) = (Pipe_Hr{k}(i,t+1)-Pipe_Hr{k}(i,t)+Pipe_Hr{k}(i+1,t+1)-Pipe_Hr{k}(i+1,t))/tau + (Pipe_Mr{k}(i+1,t)-Pipe_Mr{k}(i,t)+Pipe_Mr{k}(i+1,t+1)-Pipe_Mr{k}(i,t+1))/h*a*a/rho/g/s(k);
                                    dfh54{k}(i) = (Pipe_Hr{k}(i+1,t)-Pipe_Hr{k}(i,t)+Pipe_Hr{k}(i+1,t+1)-Pipe_Hr{k}(i,t+1))*g/h + (Pipe_Mr{k}(i+1,t+1)-Pipe_Mr{k}(i+1,t)+Pipe_Mr{k}(i,t+1)-Pipe_Mr{k}(i,t))/tau/rho/s(k) + (Pipe_Mr{k}(i,t)^2+Pipe_Mr{k}(i,t+1)^2+Pipe_Mr{k}(i+1,t)^2+Pipe_Mr{k}(i+1,t+1)^2)/4*Kf(k)/D(k)/rho/rho/s(k)/s(k);  
                                end
                            case 3
                                % MOC
                                for i = 1:M(k)
                                    dfh51{k}(i) = Pipe_Hs{k}(i+1,t+1) - Pipe_Hs{k}(i,t) + MOC_beta1(k)*(Pipe_Ms{k}(i+1,t+1) - Pipe_Ms{k}(i,t)) + MOC_beta2(k)*(Pipe_Ms{k}(i,t))^2;
                                    dfh52{k}(i) = Pipe_Hs{k}(i+1,t) - Pipe_Hs{k}(i,t+1) + MOC_beta1(k)*(Pipe_Ms{k}(i,t+1) - Pipe_Ms{k}(i+1,t)) + MOC_beta2(k)*(Pipe_Ms{k}(i+1,t))^2;
                                    dfh53{k}(i) = Pipe_Hr{k}(i+1,t+1) - Pipe_Hr{k}(i,t) + MOC_beta1(k)*(Pipe_Mr{k}(i+1,t+1) - Pipe_Mr{k}(i,t)) + MOC_beta2(k)*(Pipe_Mr{k}(i,t))^2;
                                    dfh54{k}(i) = Pipe_Hr{k}(i+1,t) - Pipe_Hr{k}(i,t+1) + MOC_beta1(k)*(Pipe_Mr{k}(i,t+1) - Pipe_Mr{k}(i+1,t)) + MOC_beta2(k)*(Pipe_Mr{k}(i+1,t))^2;
                                end
                            case 4
                                % FUS
                                for i = 1:M(k)
                                    dfh51{k}(i) = (Pipe_H{k}(i+1,t+1) - Pipe_H{k}(i+1,t))/tau + a*a/rho/g/s(k)/h*(Pipe_M{k}(i+1,t) - Pipe_M{k}(i,t));
                                    dfh52{k}(i) = g/h*(Pipe_H{k}(i+1,t) - Pipe_H{k}(i,t)) + 1/rho/s(k)/tau*(Pipe_M{k}(i+1,t+1) - Pipe_M{k}(i+1,t)) + Kf(k)/2/D(k)/rho/rho/s(k)/s(k) * (Pipe_M{k}(i+1,t))^2;
                                end
                        end 
                    end 
                    fh5 = [vertcat(dfh51{:});vertcat(dfh52{:});vertcat(dfh53{:});vertcat(dfh54{:})];
        
                    % Jfh51M Jfh52M Jfh51H Jfh51H
                    Pipe_Jfh51Ms = cell(npipes,1); Pipe_Jfh51Hs = cell(npipes,1);
                    Pipe_Jfh52Ms = cell(npipes,1); Pipe_Jfh52Hs = cell(npipes,1);
                    Pipe_Jfh53Mr = cell(npipes,1); Pipe_Jfh53Hr = cell(npipes,1);
                    Pipe_Jfh54Mr = cell(npipes,1); Pipe_Jfh54Hr = cell(npipes,1);
        
                    for k = 1:npipes
                        Pipe_Jfh51Ms{k} = zeros(M(k),M(k)+1);
                        Pipe_Jfh51Hs{k} = zeros(M(k),M(k)+1);
                        Pipe_Jfh52Ms{k} = zeros(M(k),M(k)+1);
                        Pipe_Jfh52Hs{k} = zeros(M(k),M(k)+1);
        
                        Pipe_Jfh53Mr{k} = zeros(M(k),M(k)+1);
                        Pipe_Jfh53Hr{k} = zeros(M(k),M(k)+1);
                        Pipe_Jfh54Mr{k} = zeros(M(k),M(k)+1);
                        Pipe_Jfh54Hr{k} = zeros(M(k),M(k)+1);
                    end
                    for k = 1:npipes
                        switch scheme_hydraulic
                            case 1
                                % EIS
                                for i = 1:M(k)
                                    Pipe_Jfh51Ms{k}(i,i) = -a*a/rho/g/s(k)/h;
                                    Pipe_Jfh51Ms{k}(i,i+1) = a*a/rho/g/s(k)/h;
                                    Pipe_Jfh52Ms{k}(i,i+1) = 1/rho/s(k)/tau+2*Kf(k)*Pipe_Ms{k}(i+1,t+1)/2/D(k)/rho/rho/s(k)/s(k);
                                    Pipe_Jfh51Hs{k}(i,i+1) = 1/tau;
                                    Pipe_Jfh52Hs{k}(i,i) = -g/h;
                                    Pipe_Jfh52Hs{k}(i,i+1) = g/h;
        
                                    Pipe_Jfh53Mr{k}(i,i) = -a*a/rho/g/s(k)/h;
                                    Pipe_Jfh53Mr{k}(i,i+1) = a*a/rho/g/s(k)/h;
                                    Pipe_Jfh54Mr{k}(i,i+1) = 1/rho/s(k)/tau+2*Kf(k)*Pipe_Mr{k}(i+1,t+1)/2/D(k)/rho/rho/s(k)/s(k);
                                    Pipe_Jfh53Hr{k}(i,i+1) = 1/tau;
                                    Pipe_Jfh54Hr{k}(i,i) = -g/h;
                                    Pipe_Jfh54Hr{k}(i,i+1) = g/h;
        
                                end
                            case 2
                                % CIS
                                for i = 1:M(k)
                                    % Pipe_Jfh51M{k}(i,i) = -a*a/rho/g/s(k)/h;
                                    % Pipe_Jfh51M{k}(i,i+1) = a*a/rho/g/s(k)/h;
                                    % Pipe_Jfh52M{k}(i,i) =  1/rho/s(k)/tau + Kf(k)/D(k)/rho/rho/s(k)/s(k)/4*Pipe_M{k}(i,t+1);
                                    % Pipe_Jfh52M{k}(i,i+1) = 1/rho/s(k)/tau + Kf(k)/D(k)/rho/rho/s(k)/s(k)/4*Pipe_M{k}(i+1,t+1);
                                    % Pipe_Jfh51H{k}(i,i) = 1/tau;
                                    % Pipe_Jfh51H{k}(i,i+1) = 1/tau;
                                    % Pipe_Jfh52H{k}(i,i) = -g/h;
                                    % Pipe_Jfh52H{k}(i,i+1) = g/h;
                                end
                            case 3
                                % MOC
                                for i = 1:M(k)
                                    Pipe_Jfh51Ms{k}(i,i+1) = MOC_beta1(k);
                                    Pipe_Jfh52Ms{k}(i,i) = MOC_beta1(k);
                                    Pipe_Jfh51Hs{k}(i,i+1) = 1;
                                    Pipe_Jfh52Hs{k}(i,i) = -1;
        
                                    Pipe_Jfh53Mr{k}(i,i+1) = MOC_beta1(k);
                                    Pipe_Jfh54Mr{k}(i,i) = MOC_beta1(k);
                                    Pipe_Jfh53Hr{k}(i,i+1) = 1;
                                    Pipe_Jfh54Hr{k}(i,i) = -1;
                                end
                            case 4
                                % FUS
                                for i = 1:M(k)
                                    % Pipe_Jfh52M{k}(i,i+1) = 1/rho/s(k)/tau;
                                    % Pipe_Jfh51H{k}(i,i+1) = 1/tau;
                                end
                        end
                    end
        
                    Jfh5Ms = [blkdiag(Pipe_Jfh51Ms{:}) ; blkdiag(Pipe_Jfh52Ms{:}); zeros(2*N_piece,N_piece+npipes)];
                    Jfh5Hs = [blkdiag(Pipe_Jfh51Hs{:}) ; blkdiag(Pipe_Jfh52Hs{:}); zeros(2*N_piece,N_piece+npipes)];
                    Jfh5Mr = [zeros(2*N_piece,N_piece+npipes); blkdiag(Pipe_Jfh53Mr{:}) ; blkdiag(Pipe_Jfh54Mr{:})];
                    Jfh5Hr = [zeros(2*N_piece,N_piece+npipes); blkdiag(Pipe_Jfh53Hr{:}) ; blkdiag(Pipe_Jfh54Hr{:})];
        
                    %% fh6
                    dfh61 = cell(npipes,1); dfh62 = cell(npipes,1);
                    dfh63 = cell(npipes,1); dfh64 = cell(npipes,1);
                    % supply
                    for k = 1:npipes
                        node2pipe = find(Ahs(:,k) == -1); 
                        pipe2node = find(Ahs(:,k) == 1); 
                        dfh61{k} = Pipe_Hs{k}(1,t+1) - Node_Hs(node2pipe,t+1); % o-------
                        dfh62{k} = Pipe_Hs{k}(end,t+1) - Node_Hs(pipe2node,t+1); % -------o
                    end       
                    % return 
                    for k = 1:npipes
                        node2pipe = find(Ahr(:,k) == 1); 
                        pipe2node = find(Ahr(:,k) == -1); 
                        dfh63{k} = Pipe_Hr{k}(1,t+1) - Node_Hr(node2pipe,t+1); % o-------
                        dfh64{k} = Pipe_Hr{k}(end,t+1) -Node_Hr(pipe2node,t+1); % -------o
                    end
        
                    fh6 = [vertcat(dfh61{:});vertcat(dfh62{:});vertcat(dfh63{:});vertcat(dfh64{:})];
        
                    % Jfh6Hn Jfh6H
                    Jfh61Hns = zeros(npipes,nnodes); Jfh62Hns = zeros(npipes,nnodes); Jfh63Hnr = zeros(npipes,nnodes); Jfh64Hnr = zeros(npipes,nnodes);
                    Pipe_Jfh61Hs = cell(npipes,1); Pipe_Jfh62Hs = cell(npipes,1);   Pipe_Jfh63Hr = cell(npipes,1); Pipe_Jfh64Hr = cell(npipes,1);
                    for k = 1:npipes
                        Pipe_Jfh61Hs{k} = zeros(1,M(k)+1);
                        Pipe_Jfh62Hs{k} = zeros(1,M(k)+1);
                        Pipe_Jfh63Hr{k} = zeros(1,M(k)+1);
                        Pipe_Jfh64Hr{k} = zeros(1,M(k)+1);
                    end
                    % supply
                    for k = 1:npipes
                        node2pipe = find(Ahs(:,k)==-1); % o-------
                        pipe2node = find(Ahs(:,k)==1); % -------o
                        Pipe_Jfh61Hs{k}(1,1) = 1;
                        Pipe_Jfh62Hs{k}(1,end) = 1;
                        Jfh61Hns(k,node2pipe) = -1;
                        Jfh62Hns(k,pipe2node) = -1;
                    end
                    % return 
                    for k = 1:npipes
                        node2pipe = find(Ahr(:,k)==1); % o-------
                        pipe2node = find(Ahr(:,k)==-1); % -------o
                        Pipe_Jfh63Hr{k}(1,1) = 1;
                        Pipe_Jfh64Hr{k}(1,end) = 1;
                        Jfh63Hnr(k,node2pipe) = -1;
                        Jfh64Hnr(k,pipe2node) = -1;
                    end
        
                    Jfh6Hns = [Jfh61Hns;Jfh62Hns; zeros(2*npipes,nnodes)];
                    Jfh6Hnr = [zeros(2*npipes,nnodes); Jfh63Hnr; Jfh64Hnr];
                    Jfh6Hs = [blkdiag(Pipe_Jfh61Hs{:}); blkdiag(Pipe_Jfh62Hs{:}); zeros(2*npipes,N_piece+npipes)];
                    Jfh6Hr = [zeros(2*npipes,N_piece+npipes); blkdiag(Pipe_Jfh63Hr{:}); blkdiag(Pipe_Jfh64Hr{:})];
                    
                    %% fh7
                    dfh7s = zeros(nnodes,1); dfh7r = zeros(nnodes,1);
                    % supply
                    for k = 1:nnodes
                        M_pipe2node = 0; M_node2pipe = 0;
                        pipe2node = find(Ahs(k,:)==1);
                        node2pipe = find(Ahs(k,:)==-1);
                        % ------------------ take care ------------------- %
                        if node(k,3) == 0
                            for i = 1:length(pipe2node)
                                M_pipe2node = M_pipe2node + Pipe_Ms{pipe2node(i)}(end,t+1);
                            end
                            for i = 1:length(node2pipe)
                                M_node2pipe = M_node2pipe + Pipe_Ms{node2pipe(i)}(1,t+1);
                            end
                            dfh7s(k) = M_pipe2node - M_node2pipe + Node_M(k,t+1);
                        else
                            for i = 1:length(pipe2node)
                                M_pipe2node = M_pipe2node + Pipe_Ms{pipe2node(i)}(end,t+1);
                            end
                            for i = 1:length(node2pipe)
                                M_node2pipe = M_node2pipe + Pipe_Ms{node2pipe(i)}(1,t+1);
                            end
                            dfh7s(k) = M_pipe2node - M_node2pipe - Node_M(k,t+1);
                        end
                    end
                    % return
                    for k = 1:nnodes
                        M_pipe2node = 0; M_node2pipe = 0;
                        pipe2node = find(Ahr(k,:)==-1);
                        node2pipe = find(Ahr(k,:)==1);
                        % ------------------ take care ------------------- %
                        if node(k,3) == 2
                            % leak
                            if k == nnodes
                                for i = 1:length(pipe2node)
                                    M_pipe2node = M_pipe2node + Pipe_Mr{pipe2node(i)}(end,t+1);
                                end
                                for i = 1:length(node2pipe)
                                    M_node2pipe = M_node2pipe + Pipe_Mr{node2pipe(i)}(1,t+1);
                                end
                                dfh7r(k) = M_pipe2node - M_node2pipe;
                            else
                                for i = 1:length(pipe2node)
                                    M_pipe2node = M_pipe2node + Pipe_Mr{pipe2node(i)}(end,t+1);
                                end
                                for i = 1:length(node2pipe)
                                    M_node2pipe = M_node2pipe + Pipe_Mr{node2pipe(i)}(1,t+1);
                                end
                                dfh7r(k) = M_pipe2node - M_node2pipe + Node_M(k,t+1);
                            end
                            % leak
                        else
                            for i = 1:length(pipe2node)
                                M_pipe2node = M_pipe2node + Pipe_Mr{pipe2node(i)}(end,t+1);
                            end
                            for i = 1:length(node2pipe)
                                M_node2pipe = M_node2pipe + Pipe_Mr{node2pipe(i)}(1,t+1);
                            end
                            dfh7r(k) = M_pipe2node - M_node2pipe - Node_M(k,t+1);
                        end
                    end
                    fh7 = [vertcat(dfh7s(:)); vertcat(dfh7r(:))];
                    
                    % Jfh7Mn Jfh7M
                    Jfh7sMn = zeros(nnodes,nnodes); Jfh7rMn = zeros(nnodes,nnodes);
                    Pipe_Jfh7Ms = cell(npipes,1); Pipe_Jfh7Mr = cell(npipes,1);
                    for k = 1:npipes
                        Pipe_Jfh7Ms{k} = zeros(nnodes,M(k)+1);
                        Pipe_Jfh7Mr{k} = zeros(nnodes,M(k)+1);
                    end
                    % supply
                    for k = 1:nnodes
                        pipe2node = find(Ahs(k,:)==1);
                        node2pipe = find(Ahs(k,:)==-1);
                        for i = 1:length(pipe2node)
                            Pipe_Jfh7Ms{pipe2node(i)}(k,end) = 1;
                        end
                        for i = 1:length(node2pipe)
                            Pipe_Jfh7Ms{node2pipe(i)}(k,1) = -1;
                        end
                        if node(k,3) == 0
                            Jfh7sMn(k,k) = 1;
                        else
                            Jfh7sMn(k,k) = -1;
                        end 
                    end
                    % return
                    for k = 1:nnodes
                        pipe2node = find(Ahr(k,:)==-1);
                        node2pipe = find(Ahr(k,:)==1);
                        for i = 1:length(pipe2node)
                            Pipe_Jfh7Mr{pipe2node(i)}(k,end) = 1;
                        end
                        for i = 1:length(node2pipe)
                            Pipe_Jfh7Mr{node2pipe(i)}(k,1) = -1;
                        end
                        if node(k,3) == 2
                            % leak
                            if k == nnodes
                                Jfh7rMn(k,k) = 0;
                            else
                                Jfh7rMn(k,k) = 1;
                            end
                            % leak
                        else
                            Jfh7rMn(k,k) = -1;
                        end
                    end 
                    
                    Jfh7sMn(:,ids_connect) = []; Jfh7rMn(:,ids_connect) = [];
                    Jfh7Mn = [Jfh7sMn; Jfh7rMn];
                    Jfh7Ms = [horzcat(Pipe_Jfh7Ms{:}); zeros(nnodes,N_piece+npipes)]; 
                    Jfh7Mr = [zeros(nnodes,N_piece+npipes); horzcat(Pipe_Jfh7Mr{:})];
                    
                    
                    
                    
                    %% fh8
                    % leak
                    dfhphin8 = zeros(nnodes-1,1);
                    dfhphin8(1:nnodes-1,1) = Node_Phi(1:nnodes-1,t+1) - hload_rate*Set_Phind(ceil((tau*t)/(6*60))+1,1:nnodes-1)';
                    dfhphin8(1) =  Node_Phi(1,t+1) - Phi_CHP1_0;
                    dfhphin8([ids_balance_source; ids_connect]) = [];
                    if t < t_leak1
                        dfhMn8 = Node_M(nnodes,t+1) - 0;
                    elseif t >= t_leak1 && t < t_leak2
                        dfhMn8 = Node_M(nnodes,t+1) - rho*((t-t_leak1)/(t_leak2-t_leak1))*s_leak*sqrt(2*g*Node_Hs(nnodes,t+1));
                    elseif t >= t_leak2
                        dfhMn8 = Node_M(nnodes,t+1) - rho*s_leak*sqrt(2*g*Node_Hs(nnodes,t+1));
                    end
                    % leak
                    dfhTns8 = zeros(length(ids_source),1);
                    dfhTnr8 = zeros(length(ids_load),1);
                    dfhHn8 = zeros(length(ids_balance_source),1);
        
                    for i = 1:length(ids_source)
                        dfhTns8(i) = Node_Ts{ids_source(i)}(t+1) - Set_Tsnd(ceil((tau*t)/(6*60))+1,i); 
                    end
                    for i = 1:length(ids_load)
                        if i < length(ids_load)
                            dfhTnr8(i) = Node_Tr{ids_load(i)}(t+1) - Set_Trnd(ceil((tau*t)/(6*60))+1,i); 
                        elseif i == length(ids_load)
                            if t < t_leak1
                                dfhTnr8(i) = Node_Tr{ids_load(i)}(t+1) - 40;
                            elseif t >= t_leak1
                                dfhTnr8(i) = Node_Tr{ids_load(i)}(t+1) - 0;
                            end
                        end
                    end
                    for i = 1:length(ids_balance_source)
                        dfhHn8(i) = Node_Hs(ids_balance_source(i),t+1) - (-1e-5*Pipe_Ms{223}(1,t+1)^2 - 3e-3*Pipe_Ms{223}(1,t+1) + 150);
                    end
        
                    fh8 = [dfhphin8; dfhMn8; dfhTns8; dfhTnr8; dfhHn8];
        
                    % Jfh8
                    Jfhphin8_phin = eye(nnodes,nnodes);
                    Jfhphin8_phin([ids_balance_source;ids_connect;nnodes],:) = []; Jfhphin8_phin(:,ids_connect) = [];
                    
                    JfhMn8_Mn = zeros(1,nnodes);
                    JfhMn8_Mn(1,nnodes) = 1; 
                    JfhMn8_Mn(:,ids_connect) = [];
        
                    JfhMn8_Hns = zeros(1,nnodes);
                    if t < t_leak1
                        JfhMn8_Hns(1,nnodes) = 0;
                    elseif t >= t_leak1 && t < t_leak2
                        JfhMn8_Hns(1,nnodes) = -0.5*rho*((t-t_leak1)/(t_leak2-t_leak1))*s_leak*sqrt(2*g)/sqrt(Node_Hs(nnodes,t+1));
                    elseif t >= t_leak2
                        JfhMn8_Hns(1,nnodes) = -0.5*rho*s_leak*sqrt(2*g)/sqrt(Node_Hs(nnodes,t+1));
                    end
                    % leak
        
        
                    JfhTns8_Tns = eye(nnodes,nnodes);
                    JfhTns8_Tns([ids_load;ids_connect],:) = []; 
                    JfhTnr8_Tnr = eye(nnodes,nnodes);
                    JfhTnr8_Tnr([ids_source;ids_connect],:) = [];
                    JfhHn8_Hns = eye(nnodes,nnodes);
                    JfhHn8_Hns([ids_load;ids_connect;ids_unbalance_source],:) = [];
        
                    Jfh8_phin = [Jfhphin8_phin; zeros(nsources+nloads+2,nnodes-nconnects)];
                    Jfh8_Tns = [zeros(nloads-1+nsources-1+1,nnodes); JfhTns8_Tns; zeros(nloads+1,nnodes)];
                    Jfh8_Tnr = [zeros(nloads-1+2*nsources-1+1,nnodes); JfhTnr8_Tnr; zeros(1,nnodes)];
                    Jfh8_Hns = [zeros(nloads-1+nsources-1,nnodes); JfhMn8_Hns; zeros(nsources+nloads,nnodes); JfhHn8_Hns];
                    Jfh8_Mn = [zeros(nloads-1+nsources-1,nnodes-nconnects); JfhMn8_Mn; zeros(nsources+nloads+1,nnodes-nconnects)];
        
                    %% X = -J\d
                    d_thermal = [fh1;fh2;fh3;fh4;fh5;fh6;fh7;fh8];
                    J_thermal = [zeros(2*N_piece,3*nnodes-nconnects) Jfh1Ts Jfh1Tr zeros(2*N_piece,nnodes-nconnects) Jfh1Ms Jfh1Mr zeros(2*N_piece,2*nnodes+2*npipes+2*N_piece);
                                zeros(2*npipes,nnodes-nconnects) Jfh2Tns Jfh2Tnr Jfh2Ts Jfh2Tr zeros(2*npipes,3*nnodes-nconnects+4*N_piece+4*npipes);
                                zeros(nnodes+nconnects,nnodes-nconnects) Jfh3Tns Jfh3Tnr Jfh3Ts Jfh3Tr Jfh3Mn Jfh3Ms Jfh3Mr zeros(nnodes+nconnects,2*nnodes+2*npipes+2*N_piece);
                                Jfh4phin Jfh4Tns Jfh4Tnr zeros(nnodes-nconnects,2*N_piece+2*npipes) Jfh4Mn zeros(nnodes-nconnects,4*N_piece+4*npipes+2*nnodes);
                                zeros(4*N_piece,4*nnodes-2*nconnects+2*N_piece+2*npipes) Jfh5Ms Jfh5Mr zeros(4*N_piece,2*nnodes) Jfh5Hs Jfh5Hr;
                                zeros(4*npipes,4*nnodes-2*nconnects+4*N_piece+4*npipes) Jfh6Hns Jfh6Hnr Jfh6Hs Jfh6Hr;
                                zeros(2*nnodes,3*nnodes-nconnects+2*N_piece+2*npipes) Jfh7Mn Jfh7Ms Jfh7Mr zeros(2*nnodes,2*nnodes+2*N_piece+2*npipes);
                                Jfh8_phin Jfh8_Tns Jfh8_Tnr zeros(2*nnodes-2*nconnects,2*N_piece+2*npipes) Jfh8_Mn zeros(2*nnodes-2*nconnects,2*N_piece+2*npipes) Jfh8_Hns zeros(2*nnodes-2*nconnects, 2*N_piece+2*npipes+nnodes)];
                    dX_thermal = -sparse(J_thermal)\d_thermal;
                    thermal_err = max(abs(d_thermal));
                    
                    delta_Node_Phi = dX_thermal(1:nsources+nloads);
                    delta_Node_Ts = dX_thermal(nsources+nloads+1:nnodes+nsources+nloads);
                    delta_Node_Tr = dX_thermal(nnodes+nsources+nloads+1:2*nnodes+nsources+nloads);
                    delta_Pipe_Ts = dX_thermal(2*nnodes+nsources+nloads+1:2*nnodes+nsources+nloads+N_piece+npipes);
                    delta_Pipe_Tr = dX_thermal(2*nnodes+nsources+nloads+N_piece+npipes+1:2*nnodes+nsources+nloads+2*N_piece+2*npipes);
                    delta_Node_M = dX_thermal(2*nnodes+nsources+nloads+2*N_piece+2*npipes+1:3*nnodes+nsources+nloads+2*N_piece+2*npipes-nconnects);
                    delta_Pipe_Ms = dX_thermal(3*nnodes+nsources+nloads+2*N_piece+2*npipes-nconnects+1:3*nnodes+nsources+nloads+3*N_piece+3*npipes-nconnects);
                    delta_Pipe_Mr = dX_thermal(3*nnodes+nsources+nloads+3*N_piece+3*npipes-nconnects+1:3*nnodes+nsources+nloads+4*N_piece+4*npipes-nconnects);
                    delta_Node_Hs = dX_thermal(3*nnodes+nsources+nloads+4*N_piece+4*npipes-nconnects+1:4*nnodes+nsources+nloads+4*N_piece+4*npipes-nconnects);
                    delta_Node_Hr = dX_thermal(4*nnodes+nsources+nloads+4*N_piece+4*npipes-nconnects+1:5*nnodes+nsources+nloads+4*N_piece+4*npipes-nconnects);
                    delta_Pipe_Hs = dX_thermal(5*nnodes+nsources+nloads+4*N_piece+4*npipes-nconnects+1:5*nnodes+nsources+nloads+5*N_piece+5*npipes-nconnects);
                    delta_Pipe_Hr = dX_thermal(5*nnodes+nsources+nloads+5*N_piece+5*npipes-nconnects+1:5*nnodes+nsources+nloads+6*N_piece+6*npipes-nconnects);
        
                    Node_Phi(1,t+1) = Node_Phi(1,t+1) + delta_Node_Phi(1);
                    Node_Phi(224,t+1) = Node_Phi(224,t+1) + delta_Node_Phi(114);
                    Node_Phi(ids_load,t+1) = Node_Phi(ids_load,t+1) + delta_Node_Phi(setdiff(1:length(delta_Node_Phi),[1,114]));
        
                    Node_M(1,t+1) = Node_M(1,t+1) + delta_Node_M(1);
                    Node_M(224,t+1) = Node_M(224,t+1) + delta_Node_M(114);
                    Node_M(ids_load,t+1) = Node_M(ids_load,t+1) + delta_Node_M(setdiff(1:length(delta_Node_M),[1,114]));
        
                    for k = 1:nnodes
                        Node_Ts{k}(t+1) = Node_Ts{k}(t+1) + delta_Node_Ts(k);
                        Node_Tr{k}(t+1) = Node_Tr{k}(t+1) + delta_Node_Tr(k);
                        Node_Hs(k,t+1) = Node_Hs(k,t+1) + delta_Node_Hs(k);
                        Node_Hr(k,t+1) = Node_Hr(k,t+1) + delta_Node_Hr(k);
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
                            Pipe_Ms{k}(i,t+1) = Pipe_Ms{k}(i,t+1) + delta_Pipe_Ms(delta_id);
                            Pipe_Mr{k}(i,t+1) = Pipe_Mr{k}(i,t+1) + delta_Pipe_Mr(delta_id);
                            Pipe_Hs{k}(i,t+1) = Pipe_Hs{k}(i,t+1) + delta_Pipe_Hs(delta_id);
                            Pipe_Hr{k}(i,t+1) = Pipe_Hr{k}(i,t+1) + delta_Pipe_Hr(delta_id);
                        end
                    end
                end
        
                %% CHP2 
                Phi_CHP2 = Node_Phi(224,t+1);
                z2 = 1.1; Pcon2 = 180;
                P_CHP2 = Pcon2 - Phi_CHP2/z2;
        
                %% EPS
                [baseMVA,bus,gen,branch,success,et] = runpf(EPSdata);
                U = bus(:,8); cita = bus(:,9); S = zeros(length(branch(:,1)));
                for k = 1:length(branch(:,1))
                    S(branch(k,1),branch(k,2)) = abs(branch(k,14)+1i*branch(k,15));
                    S(branch(k,2),branch(k,1)) = abs(branch(k,16)+1i*branch(k,17));
                end
                nbus = length(bus(:,1));
        
                %% 224 - CHP1 electric slack bus
                P_CHP1 = gen(1,2);
                Phi_CHP1 = P_CHP1*Cm1;
                Phi_CHP1_err = abs(Phi_CHP1_0-Phi_CHP1);
                Phi_CHP1_0 = Phi_CHP1;
        
            end
            %% record power
            for i = 1:nbus
                Ut{i}(t+1) = U(i);
                citat{i}(t+1) = cita(i);
            end
            St{t+1} = S;
            Pt(t+1,:) = [P_CHP1, P_CHP2]; 
            Phit(t+1,:) = [Phi_CHP1_0, Phi_CHP2];
        
        end
    
        Fig9_CHP1 = abs(max(real(Pt(101:190,1)))-min(real(Pt(101:190,1))));
        Fig9_CHP2 = abs(max(real(Pt(101:190,2)))-min(real(Pt(101:190,2))));
        for k = 1:nbus
            Fig9_Ut(k) = max(Ut{k}(101:190))-min(Ut{k}(101:190));
            Fig9_citat(k) = max(citat{k}(101:190))-min(citat{k}(101:190));
        end
        Fig9_U = max(Fig9_Ut);
        Fig9_cita = max(Fig9_citat);
        Fig9_1(ceil((eload_rate-0.2)/0.05),ceil((hload_rate-0.2)/0.05)) = Fig9_CHP1;
        Fig9_2(ceil((eload_rate-0.2)/0.05),ceil((hload_rate-0.2)/0.05)) = Fig9_CHP2;
        Fig9_3(ceil((eload_rate-0.2)/0.05),ceil((hload_rate-0.2)/0.05)) = Fig9_U;
        Fig9_4(ceil((eload_rate-0.2)/0.05),ceil((hload_rate-0.2)/0.05)) = Fig9_cita;
    end
end
toc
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
    plot(t,Node_Phi(i,t));hold on;
end
title('NodePhi-t'); xlabel('t'); ylabel('Phi(MW)');

figure(2);
subplot(2,1,1);
for i = 1:nnodes
    plot(t,Node_Hs(i,t));hold on;
end
title('NodeHs-t'); xlabel('t'); ylabel('H(m)');

subplot(2,1,2);
for i = 1:nnodes
    plot(t,Node_Hr(i,t));hold on;
end
title('NodeHr-t'); xlabel('t'); ylabel('H(m)');

figure(3);
subplot(2,1,1);
for i = 1:nnodes
    plot(t,Node_Ts{i}(t));hold on;
end
title('NodeTs-t'); xlabel('t'); ylabel('Ts(C)');

subplot(2,1,2);
for i = 1:nnodes-1
    plot(t,Node_Tr{i}(t));hold on;
end
title('NodeTr-t'); xlabel('t'); ylabel('Tr(C)');

figure(4);
subplot(2,1,1);
for i = 1:2
    plot(t,Pt(t,i));hold on;
end
title('CHP P-t'); xlabel('t'); ylabel('P(MW)');legend('P_CHP1', 'P_CHP2');


subplot(2,1,2);
for i = 1:2
    plot(t,Phit(t,i));hold on;
end
title('CHP Phi-t'); xlabel('t'); ylabel('Phi(MW)');legend('Phi_CHP1', 'Phi_CHP2');

figure(5);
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
