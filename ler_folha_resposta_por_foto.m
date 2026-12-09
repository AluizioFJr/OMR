function resultado = ler_folha_resposta_por_foto(nomeImagem, debugPlot)
% Código de retificação de Ariane Chiminazzo e Matheus Salvi
% (projeto OMR, IF69D, UTFPR, 2025.2), com detecção local dos marcadores.
% Lê a foto, detecta os 4 marcadores dos cantos, aplica transformação
% projetiva pro tamanho original (2480x3508), e então utiliza
% ler_folha_resposta_retificada na imagem corrigida.
    if nargin < 2
        debugPlot = true;
    end

    % LER FOTO
    Iorig = imread(nomeImagem);
    if size(Iorig,3) == 3
        G = rgb2gray(Iorig);
    else
        G = Iorig;
    end

    % Detecta os marcadores em uma cópia reduzida e retifica a foto original.
    G = im2double(G);
    [Hf, Wf] = size(G);
    reducao = min(1, 1600 / max(Hf, Wf));
    if reducao < 1
        G = imresize(G, round([Hf Wf] * reducao));
    end
    [H, W] = size(G);

    larguraOrig = 2480;
    alturaOrig = 3508;
    ladoQuadOrig = 80;
    ladoQuadEst = ladoQuadOrig * mean([H / alturaOrig, W / larguraOrig]);
    areaMin = (0.5 * ladoQuadEst)^2;
    areaMax = (2 * ladoQuadEst)^2;

    % Compara cada pixel com a iluminação da vizinhança para tolerar sombras.
    fundo = imgaussfilt(G, max(2, 0.75 * ladoQuadEst));
    BW = fundo - G > 0.13;

            % if debugPlot
            %     figure('Name', 'Pre-processamento e segmentacao');
            % 
            %     subplot(2,3,1);
            %     imshow(Iorig);
            %     title('Fotografia original');
            % 
            %     subplot(2,3,2);
            %     imshow(G);
            %     title('Escala de cinza reduzida');
            % 
            %     subplot(2,3,3);
            %     imshow(fundo);
            %     title('Fundo estimado');
            % 
            %     subplot(2,3,4);
            %     imshow(fundo - G, []);
            %     title('Contraste local');
            % 
            %     subplot(2,3,5);
            %     imshow(BW);
            %     title('Mascara binaria');
            % end

    stats = regionprops(BW, 'Area', 'BoundingBox', 'Centroid', 'Extent');

    candidatos = zeros(0, 3);
    for i = 1:numel(stats)
        caixa = stats(i).BoundingBox;
        aspecto = caixa(3) / caixa(4);
        area = stats(i).Area;
        if area >= areaMin && area <= areaMax && ...
                aspecto >= 0.55 && aspecto <= 1.6 && stats(i).Extent >= 0.48
            candidatos(end+1, :) = [stats(i).Centroid, area]; %#ok<AGROW>
        end
    end

    if size(candidatos, 1) < 4
        error('Menos de quatro marcadores encontrados. Confira os cantos na foto.');
    end

    % Entre os candidatos maiores, procura o quadrilátero convexo mais amplo.
    % Assim uma marca no interior não toma o lugar de um canto menor.
    candidatos = sortrows(candidatos, -3);
    grupos = nchoosek(1:min(12, size(candidatos, 1)), 4);
    maiorArea = 0;
    pontos = [];
    for i = 1:size(grupos, 1)
        grupo = sortrows(candidatos(grupos(i, :), 1:2), 2);
        topo = sortrows(grupo(1:2, :), 1);
        base = sortrows(grupo(3:4, :), -1);
        cantos = [topo; base]; % superior esq., superior dir., inferior dir., inferior esq.
        lados = circshift(cantos, -1, 1) - cantos;
        proximos = circshift(lados, -1, 1);
        giros = lados(:, 1) .* proximos(:, 2) - lados(:, 2) .* proximos(:, 1);
        area = polyarea(cantos(:, 1), cantos(:, 2));
        if all(giros > 0) && area > maiorArea
            maiorArea = area;
            pontos = cantos;
        end
    end
    if maiorArea < 0.12 * H * W
        error('Os marcadores encontrados não delimitam a folha. Confira os cantos na foto.');
    end

    % Volta dos centros de pixel da cópia para as coordenadas da foto.
    movingPoints = (pontos - 0.5) .* [Wf / W, Hf / H] + 0.5;

            % if debugPlot
            %     figure('Name', 'Selecao dos marcadores');
            % 
            %     subplot(1,2,1);
            %     imshow(G);
            %     hold on;
            % 
            %     plot(candidatos(:,1), candidatos(:,2), ...
            %         'yo', 'MarkerSize', 8, 'LineWidth', 1.5);
            % 
            %     title(sprintf('Candidatos filtrados: %d', ...
            %         size(candidatos,1)));
            % 
            %     hold off;
            % 
            %     subplot(1,2,2);
            %     imshow(G);
            %     hold on;
            % 
            %     plot(pontos(:,1), pontos(:,2), ...
            %         'ro', 'MarkerSize', 10, 'LineWidth', 2);
            % 
            %     contorno = [pontos; pontos(1,:)];
            % 
            %     plot(contorno(:,1), contorno(:,2), ...
            %         'g-', 'LineWidth', 2);
            % 
            %     title('Quatro marcadores selecionados');
            %     hold off;
            % end

    % PONTOS DE DESTINO: CENTROS DOS QUADRADOS NA FOLHA ORIGINAL 
    W0 = larguraOrig;
    H0 = alturaOrig;

    margem = 120; % mesmo de desenharMarcadoresCantos
    tamQuad = ladoQuadOrig; % 80

    % centros dos marcadores na folha gerada
    dst_TL = [margem + tamQuad/2, margem + tamQuad/2      ];
    dst_TR = [W0 - margem - tamQuad/2, margem + tamQuad/2      ];
    dst_BL = [margem + tamQuad/2, H0 - margem - tamQuad/2 ];
    dst_BR = [W0 - margem - tamQuad/2, H0 - margem - tamQuad/2 ];

    fixedPoints = [dst_TL; dst_TR; dst_BR; dst_BL];

    % AJUSTAR TRANSFORMAÇÃO PROJETIVA E RETIFICAR 
    tform = fitgeotrans(movingPoints, fixedPoints, 'projective');

    outputRef = imref2d([H0 W0]); % quero exatamente 3508x2480
    Icorrigida = imwarp(Iorig, tform, 'OutputView', outputRef);

    % DEBUG
    if debugPlot
        figure;
        subplot(1,2,1);
        imshow(Iorig); hold on;
        plot(movingPoints(:,1), movingPoints(:,2), 'ro', 'MarkerSize', 10, 'LineWidth',2);
        title('Foto original com marcadores detectados');

        subplot(1,2,2);
        imshow(Icorrigida);
        title('Folha retificada (2480 x 3508)');
    end

    % LER AS MARCAS NA FOLHA RETIFICADA
    resultado = ler_folha_resposta_retificada(Icorrigida, debugPlot);
end
