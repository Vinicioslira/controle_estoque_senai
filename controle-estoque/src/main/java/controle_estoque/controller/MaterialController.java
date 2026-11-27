
package controle_estoque.controller;

import controle_estoque.entity.Material;
import controle_estoque.repository.MaterialRepository;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import org.springframework.web.bind.annotation.CrossOrigin;

@CrossOrigin(origins = "*")
@RestController
@RequestMapping("/api/materiais")
public class MaterialController {

    private final MaterialRepository repository;

    public MaterialController(MaterialRepository repository) {
        this.repository = repository;
    }

    // Listar todos os materiais
    @GetMapping
    public List<Material> listar() {
        return repository.findAll();
    }

    // Buscar material pelo ID
    @GetMapping("/{id}")
    public ResponseEntity<Material> buscarPorId(@PathVariable Long id) {
        return repository.findById(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    // Cadastrar material
    @PostMapping
    public Material cadastrar(@RequestBody Material material) {
        return repository.save(material);
    }

    // Atualizar material
    @PutMapping("/{id}")
    public ResponseEntity<Material> atualizar(
            @PathVariable Long id,
            @RequestBody Material dados) {

        return repository.findById(id)
                .map(material -> {
                    material.setNome(dados.getNome());
                    material.setQuantidade(dados.getQuantidade());
                    material.setQuantidadeMinima(dados.getQuantidadeMinima());

                    return ResponseEntity.ok(repository.save(material));
                })
                .orElse(ResponseEntity.notFound().build());
    }

    // Excluir material
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> excluir(@PathVariable Long id) {

        if (!repository.existsById(id)) {
            return ResponseEntity.notFound().build();
        }

        repository.deleteById(id);
        return ResponseEntity.noContent().build();
    }
}
