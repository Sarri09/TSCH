% -----------------------------------------------------------------
% SCRIPT: routingoverlaps.m (CORRECCIÓN FINAL)
% -----------------------------------------------------------------
% Corregido el error de "Output argument not assigned".
% -----------------------------------------------------------------

clear; 
clc; 
close all;

%% Parámetros de Análisis
k = 5; % Número de gateways

%% Paso 1: Cargar el Dataset de Topologías
nombre_archivo_in = 'dataset_topologias.mat';

if ~exist(nombre_archivo_in, 'file')
    fprintf('Error: No se encuentra el archivo "%s".\n', nombre_archivo_in);
    return;
end

% Cargamos 'topos', 'N', 'lambda', 'K', y 'rng_state'
load(nombre_archivo_in); 
fprintf('Dataset cargado. Procesando %d topologías...\n', K);

%% Paso 2: Restaurar el estado del RNG
rng(rng_state);

%% Paso 3: Procesar cada topología
topos_procesados = cell(1, K);
all_avg_hops = zeros(1, K);
all_overlaps = zeros(1, K);
all_gateways = cell(1, K); 
console_output = cell(K, 1);

for i = 1:K
    topo_actual = topos{i};
    G = topo_actual.G;
    
    [gateways, gw_console_str] = selecMultigateway_Final(G, k, i);
    
    [avg_hops, overlap_count, all_paths] = calculateMetrics_Final(G, gateways, N);
    
    % Guardar resultados
    topo_actual.gateways = gateways;
    topo_actual.metrics.avg_hops = avg_hops;
    topo_actual.metrics.overlap_count = overlap_count;
    topo_actual.metrics.all_paths_to_gw = all_paths; % Ahora 'all_paths' sí tiene valor
    
    topos_procesados{i} = topo_actual;
    all_avg_hops(i) = avg_hops;
    all_overlaps(i) = overlap_count;
    all_gateways{i} = gateways; 

    metrics_console_str = sprintf('Topologia %d: N=%d, λ=%f(Saltos promedio:%f — Overlaps: %d)', ...
                                   i, N, lambda, avg_hops, overlap_count);
    console_output{i} = sprintf('%s\n%s\n-----------------\n', gw_console_str, metrics_console_str);

end

%% Paso 4: Guardar el nuevo Dataset
nombre_archivo_out = 'dataset_metricas_spectral_degree.mat';
save(nombre_archivo_out, 'topos_procesados', 'K', 'N', 'lambda', 'k', ...
     'all_avg_hops', 'all_overlaps', 'all_gateways', 'console_output');

fprintf('--------------------------------------------------\n');
fprintf('¡Procesamiento completado!\n');
fprintf('Resultados guardados en: %s\n', nombre_archivo_out);
fprintf('--------------------------------------------------\n');
fprintf('Resumen de métricas (promedio de %d topologías):\n', K);
fprintf('  - Saltos promedio: %.6f\n', mean(all_avg_hops));
fprintf('  - Overlaps (original): %.0f\n', mean(all_overlaps));
fprintf('--------------------------------------------------\n');


%% -----------------------------------------------------------------
%  FUNCIONES AUXILIARES (COPIADAS TEXTUALMENTE)
%  -----------------------------------------------------------------

function [gateways, console_str] = selecMultigateway_Final(G, k, i)
    % (Función textual de la "fuente de verdad")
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
    % (Función textual de la "fuente de verdad")
    
    k = numel(gateways); % k=5
    paths = cell(1,N);
    
    % 1. Cálculo de rutas (con el bucle gi=1:k)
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
    
    % 2. Métrica de Saltos
    hops = cellfun(@(p) numel(p)-1, paths);
    avg_hops = mean(hops);
    
    % 3. Métrica de Overlaps (SIN 'setdiff')
    ov = 0;
    for a = 1:N-1
        for b = a+1:N
            ov = ov + numel(intersect(paths{a}, paths{b}));  
        end
    end
    overlap_count = ov;

    % ¡¡¡AQUÍ ESTÁ LA CORRECCIÓN!!!
    % Asignamos la variable interna 'paths' a la
    % variable de salida 'all_paths'.
    all_paths = paths; 
end