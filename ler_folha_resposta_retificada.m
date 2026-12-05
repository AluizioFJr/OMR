function resultado = ler_folha_resposta_retificada(nomeImagem, debugPlot)
% Lê as marcas nas posições previstas pelo modelo de folha original.
% Referência do layout: Ariane Chiminazzo e Matheus Salvi, OMR, IF69D,
% UTFPR, 2025.2.

    if nargin < 2
        debugPlot = true;
    end

    if ischar(nomeImagem) || isstring(nomeImagem)
        I = imread(nomeImagem);
    else
        I = nomeImagem;
    end

    if size(I, 3) == 3
        G = im2double(rgb2gray(I));
    else
        G = im2double(I);
    end

    % Normaliza a resolução caso a entrada já retificada esteja redimensionada.
    if ~isequal(size(G), [3508 2480])
        G = imresize(G, [3508 2480]);
        I = imresize(I, [3508 2480]);
    end

    % Centros na imagem do modelo de 2480 x 3508 pixels.
    xTipo = 350 + (0:3) * 180;
    yTipo = 400 * ones(1, 4);
    questoes = (0:49)';
    xRespostas = 350 + 1000 * floor(questoes / 25) + (0:4) * 100;
    yRespostas = repmat(600 + 60 * mod(questoes, 25), 1, 5);

    % A máscara interna evita o contorno impresso. O anel externo estima
    % a intensidade local do papel. O percentil 75 reduz a influência de
    % tinta e contornos das bolhas vizinhas sobre a estimativa do fundo.
    [dx, dy] = meshgrid(-40:40);
    distancia2 = dx.^2 + dy.^2;
    interior = distancia2 <= 16^2;
    fundo = distancia2 >= 32^2 & distancia2 <= 40^2;
    posicaoPercentil = ceil(0.75 * nnz(fundo));

    xs = [xTipo(:); xRespostas(:)];
    ys = [yTipo(:); yRespostas(:)];
    contrastes = zeros(size(xs));
    for i = 1:numel(xs)
        recorte = G(ys(i)-40:ys(i)+40, xs(i)-40:xs(i)+40);
        intensidadesFundo = sort(recorte(fundo));
        contrastes(i) = intensidadesFundo(posicaoPercentil) - mean(recorte(interior));
    end

    limiar = 0.12;
    marcasTipo = contrastes(1:4)' >= limiar;
    marcasRespostas = reshape(contrastes(5:end) >= limiar, size(xRespostas));

    % Tipo válido exige uma única marca. Respostas usam 0 para branco,
    % 1 a 5 para A a E, e -1 para múltiplas marcas.
    tipos = 'ABCD';
    tipoProva = '';
    if nnz(marcasTipo) == 1
        tipoProva = tipos(marcasTipo);
    end
    respostas = (double(marcasRespostas) * (1:5)')';
    multiplas = sum(marcasRespostas, 2)' > 1;
    respostas(multiplas) = -1;

    preenchidas = [marcasTipo(:); marcasRespostas(:)];
    centros = [xs ys];
    resultado = struct('tipoProva', tipoProva, 'respostas', respostas, ...
        'centersFilled', centros(preenchidas, :), ...
        'radiiFilled', 25 * ones(nnz(preenchidas), 1));

    if debugPlot
        multiplasPorBolha = repmat(multiplas', 1, 5);
        multiplasPorBolha = [repmat(nnz(marcasTipo) > 1, 4, 1); multiplasPorBolha(:)];

        figure;
        imshow(I);
        hold on;
        desenhar_bolhas(centros(~preenchidas, :), 'b');
        desenhar_bolhas(centros(preenchidas & ~multiplasPorBolha, :), 'g');
        desenhar_bolhas(centros(preenchidas & multiplasPorBolha, :), [1 0.5 0]);
        title(sprintf('Tipo: %s | Em branco: %d | Múltiplas: %d', ...
            tipoProva, nnz(respostas == 0), nnz(multiplas)));
        hold off;
    end
end

function desenhar_bolhas(centros, cor)
    if ~isempty(centros)
        viscircles(centros, 25 * ones(size(centros, 1), 1), ...
            'Color', cor, 'LineWidth', 0.75);
    end
end
