clear; 
clc; 
close all;

k = 5; % Número de gateways

nombre_archivo_in = 'dataset_topologias.mat';

if ~exist(nombre_archivo_in, 'file')
    fprintf('No se encuentra el archivo "%s".\n', nombre_archivo_in);
    return;
end

% Carga 'topos', 'N', 'lambda', 'K', y 'rng_state'
load(nombre_archivo_in); 
fprintf('Procesando %d topologías...\n', K);

rng(rng_state);

%% Procesa cada topologia a continuacion
topos_procesados = cell(1, K);
all_avg_hops = zeros(1, K);
all_overlaps = zeros(1, K);
all_gateways = cell(1, K); 
console_output = cell(K, 1);

% Copiar logica de antes pero trabajando con otros archivos (los 3 archivos)
for i = 1:K
    topo_actual = topos{i};
    G = topo_actual.G;
    
    [gateways, gw_console_str] = selecMultigateway_Final(G, k, i);
    
    [avg_hops, overlap_count, all_paths] = calculateMetrics_Final(G, gateways, N);
    
    % Guarda resultados
    topo_actual.gateways = gateways;
    topo_actual.metrics.avg_hops = avg_hops;
    topo_actual.metrics.overlap_count = overlap_count;
    topo_actual.metrics.all_paths_to_gw = all_paths;
    
    topos_procesados{i} = topo_actual;
    all_avg_hops(i) = avg_hops;
    all_overlaps(i) = overlap_count;
    all_gateways{i} = gateways; 

    metrics_console_str = sprintf('Topologia %d: N=%d, λ=%f(Saltos promedio:%f — Overlaps: %d)', ...
                                   i, N, lambda, avg_hops, overlap_count);
    console_output{i} = sprintf('%s\n%s\n-----------------\n', gw_console_str, metrics_console_str);

end

%% Guarda el nuevo Dataset
nombre_archivo_out = 'dataset_metricas_spectral_degree.mat';
save(nombre_archivo_out, 'topos_procesados', 'K', 'N', 'lambda', 'k', ...
     'all_avg_hops', 'all_overlaps', 'all_gateways', 'console_output');

fprintf('--------------------------------------------------\n');
fprintf('Exito!\n');
fprintf('Archivo generado: %s\n', nombre_archivo_out);
fprintf('--------------------------------------------------\n');
fprintf('Resumen de métricas (promedio de %d topologías):\n', K);
fprintf('  - Saltos promedio: %.6f\n', mean(all_avg_hops));
fprintf('  - Overlaps (original): %.0f\n', mean(all_overlaps));
fprintf('--------------------------------------------------\n');


% Funciones textuales del archivo 
function [gateways, console_str] = selecMultigateway_Final(G, k, i)

    A = adjacency(G);     
    idx = spectralcluster(A, k);                      
    C_deg = centrality(G, 'degree');                 
    gateways = zeros(1,k);
    for ci = 1:k
        members = find(idx == ci);
        [~,best] = max(C_deg(members));
        gateways(ci) = members(best);
    end

    str_part1 = sprintf('Topologia %d: Gateways(', i);
    str_part2 = '';
    for ci = 1:k
        str_part2 = [str_part2, sprintf(' Gatrway %d: %d', ci, gateways(ci))];
    end
    console_str = [str_part1, str_part2, ')'];
end


function [avg_hops, overlap_count, all_paths] = calculateMetrics_Final(G, gateways, N)
    
    k = numel(gateways); % k=5
    paths = cell(1,N);
    
    % Calculo de rutas (con el bucle gi=1:k)
    for v = 1:N
        bestDist = Inf;
        bestPath = [];
        for gi = 1:k
            if isnan(gateways(gi))
                continue;
            end
            
            pth = shortestpath(G, v, gateways(gi), "Method", "positive");   
            d = numel(pth)-1;
            
            if d == 0 && v == gateways(gi)
                 bestDist = d;
                 bestPath = pth;
                 break; 
            elseif d < bestDist && d > 0 
                bestDist = d;
                bestPath = pth;
            elseif d < bestDist && isempty(bestPath) 
                bestDist = d;
                bestPath = pth;
            end
        end
        paths{v} = bestPath;
    end
    
    % Métrica de Saltos
    hops = cellfun(@(p) numel(p)-1, paths);
    avg_hops = mean(hops);
    
    % Métrica de Overlaps
    ov = 0;
    for a = 1:N-1
        for b = a+1:N
            ov = ov + numel(intersect(paths{a}, paths{b}));  
        end
    end
    overlap_count = ov;
    all_paths = paths; 
end