clear; 
clc; 
close all;

nombre_archivo = 'dataset_topologias.mat';

if ~exist(nombre_archivo, 'file')
    fprintf('Error: file "%s" not found.\n', nombre_archivo);
    return; 
end

load(nombre_archivo);

fprintf('(N=%d, λ=%.3f)\n', K, N, lambda);

while true
    prompt = sprintf('\nNumero de topologia (0 para salir): ', K);
    topo_num = input(prompt);

    if topo_num == 0
        break;
    end

    if topo_num < 1 || topo_num > K || floor(topo_num) ~= topo_num
        fprintf('Error: Debe ser un entero entre 1 y %d.\n', K);
        continue;
    end

    G_actual = topos{topo_num}.G;

    figure; 
    plot(G_actual, 'Layout', 'force');
    
    titulo = sprintf('Visualización de topologia %d', topo_num);
    title(titulo);
    
    fprintf('Mostrando topología %d.\n', topo_num);
end