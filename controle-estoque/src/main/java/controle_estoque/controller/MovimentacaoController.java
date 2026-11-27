
package controle_estoque.controller;

import controle_estoque.entity.Material;
import controle_estoque.entity.Movimentacao;
import controle_estoque.repository.MaterialRepository;
import controle_estoque.repository.MovimentacaoRepository;

import org.springframework.http.HttpStatus;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;

@RestController
@RequestMapping("/api/movimentacoes")
@CrossOrigin(origins = "*")
public class MovimentacaoController {

    private final MovimentacaoRepository movimentacaoRepository;
    private final MaterialRepository materialRepository;

    public MovimentacaoController(
            MovimentacaoRepository movimentacaoRepository,
            MaterialRepository materialRepository) {

        this.movimentacaoRepository = movimentacaoRepository;
        this.materialRepository = materialRepository;
    }

    @GetMapping
    public List<Movimentacao> listar() {
        return movimentacaoRepository.findAll();
    }

    @PostMapping
    @Transactional
    public Movimentacao cadastrar(@RequestBody Movimentacao movimentacao) {

        if (movimentacao.getQuantidade() == null
                || movimentacao.getQuantidade() <= 0) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "A quantidade deve ser maior que zero."
            );
        }

        if (!"ENTRADA".equals(movimentacao.getTipo())
                && !"SAIDA".equals(movimentacao.getTipo())) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "Tipo deve ser ENTRADA ou SAIDA."
            );
        }

        Material material = materialRepository
                .findById(movimentacao.getMaterialId())
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND,
                        "Material não encontrado."
                ));

        int quantidadeAtual = material.getQuantidade();
        int quantidadeMovimentada = movimentacao.getQuantidade();

        if ("ENTRADA".equals(movimentacao.getTipo())) {
            material.setQuantidade(
                    quantidadeAtual + quantidadeMovimentada
            );
        } else {
            if (quantidadeMovimentada > quantidadeAtual) {
                throw new ResponseStatusException(
                        HttpStatus.BAD_REQUEST,
                        "Estoque insuficiente."
                );
            }

            material.setQuantidade(
                    quantidadeAtual - quantidadeMovimentada
            );
        }

        movimentacao.setMaterial(material.getNome());

        materialRepository.save(material);

        return movimentacaoRepository.save(movimentacao);
    }
}
