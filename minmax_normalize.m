function normalized_data = minmax_normalize(data)
    % 检查输入是否为列向量
    if ~isvector(data) || size(data, 2) ~= 1
        error('输入必须是一列数据');
    end
    
    % 计算数据的最大值和最小值
    max_val = max(data);
    min_val = min(data);
    
    % 检查最大值和最小值是否相等
    if max_val == min_val
        error('所有数据值相同，无法进行归一化');
    end
    
    % 进行最大最小值归一化
    normalized_data = (data - min_val) / (max_val - min_val);
end