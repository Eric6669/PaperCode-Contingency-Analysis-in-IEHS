% Hn
% filePath1 = 'CaseI\IEHS+HTS\S1\Hn.mat'; 
% filePath2 = 'CaseI\IEHS+HTS\M1-1load\Hn.mat'; 
% filePath3 = 'CaseI\IEHS+HTS\S3\Hn.mat'; 
% data1 = load(filePath1);
% data1 = data1.Node_Hs(:,36002:108001);
% 
% data2 = load(filePath2);
% data2 = data2.Node_Hs(:,7202:21601);
% 
% data3 = load(filePath3);
% data3 = data3.Node_Hs(:,3602:10801);



% Ts
% filePath1 = 'CaseI\IEHS+HTS\S1\Tsn.mat'; 
% filePath2 = 'CaseI\IEHS+HTS\M1-1load\Tsn.mat'; 
% filePath3 = 'CaseI\IEHS+HTS\S3\Tsn.mat'; 
% 
% data1 = load(filePath1);
% data1 = data1.Node_Ts{1}(36002:108001)';
% 
% data2 = load(filePath2);
% data2 = data2.Node_Ts{1}(7202:21601)';
% 
% data3 = load(filePath3);
% data3 = data3.Node_Ts{1}(3602:10801)';



% Tr
filePath1 = 'CaseI\IEHS+HTS\S1\Trn.mat'; 
filePath2 = 'CaseI\IEHS+HTS\M1-1load\Trn.mat'; 
filePath3 = 'CaseI\IEHS+HTS\S3\Trn.mat'; 

data1 = load(filePath1);
data1 = data1.Node_Tr{1}(36002:108001)';

data2 = load(filePath2);
data2 = data2.Node_Tr{1}(7202:21601)';

data3 = load(filePath3);
data3 = data3.Node_Tr{1}(3602:10801)';



% Mn
% filePath1 = 'CaseI\IEHS+HTS\S1\Mn.mat'; 
% filePath2 = 'CaseI\IEHS+HTS\M1-1load\Mn.mat'; 
% filePath3 = 'CaseI\IEHS+HTS\S3\Mn.mat'; 
% data1 = load(filePath1);
% data1 = data1.Node_M(:,36002:108001);
% 
% data2 = load(filePath2);
% data2 = data2.Node_M(:,7202:21601);
% 
% data3 = load(filePath3);
% data3 = data3.Node_M(:,3602:10801);




[MRE_data1, MRE_data2] = calculate_mre_sampling(data1, data2, data3);

function [MRE_data1, MRE_data2] = calculate_mre_sampling(data1, data2, data3)
    % 确保输入数据的行数一致
    [m1, n1] = size(data1);
    [m2, n2] = size(data2);
    [m3, n3] = size(data3);

    if m1 ~= m2 || m1 ~= m3
        error('data1, data2, and data3 must have the same number of rows.');
    end
    
    % 定义时间尺度
    t1 = linspace(0, 1, n1); % data1 的时间尺度
    t2 = linspace(0, 1, n2); % data2 的时间尺度
    t3 = linspace(0, 1, n3); % data3 的时间尺度
    t_new = linspace(0, 1, n3); % 目标时间尺度（7200点）

    % 插值 data1 和 data2 到 data3 的时间尺度
    data1_interp = interp1(t1, data1', t_new, 'linear', 'extrap')'; % 插值到 t_new
    data2_interp = interp1(t2, data2', t_new, 'linear', 'extrap')'; % 插值到 t_new
    
    % data3 不需要插值，因为其已经在目标时间尺度上
    data3_interp = data3; 
    
    % 计算平均相对误差 (MRE)
    epsilon = 1e-8; % 防止除零
    relative_error_data1 = abs(data1_interp - data3_interp) ./ (abs(data3_interp) + epsilon);
    relative_error_data2 = abs(data2_interp - data3_interp) ./ (abs(data3_interp) + epsilon);
    
    % 计算平均值
    MRE_data1 = mean(relative_error_data1(:));
    MRE_data2 = mean(relative_error_data2(:));
    
    % 输出结果
    fprintf('MRE for data1 with respect to data1: %.6f\n', MRE_data1);
    fprintf('MRE for data2 with respect to data2: %.6f\n', MRE_data2);
end


