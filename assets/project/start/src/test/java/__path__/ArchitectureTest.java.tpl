package __package__;

import com.tngtech.archunit.core.domain.JavaClasses;
import com.tngtech.archunit.core.importer.ClassFileImporter;
import com.tngtech.archunit.core.importer.ImportOption;
import org.junit.jupiter.api.Test;

import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.noClasses;
import static com.tngtech.archunit.library.Architectures.layeredArchitecture;
import static com.tngtech.archunit.library.dependencies.SlicesRuleDefinition.slices;

class ArchitectureTest {
    private static final JavaClasses PRODUCTION = new ClassFileImporter()
            .withImportOption(ImportOption.Predefined.DO_NOT_INCLUDE_TESTS)
            .importPackages("__package__");

    @Test
    void moduleDependenciesPointInward() {
        layeredArchitecture().consideringOnlyDependenciesInLayers()
                .layer("Start").definedBy("__package__", "__package__.config..")
                .layer("Adapter").definedBy("__package__.web..", "__package__.job..",
                        "__package__.listener..", "__package__.rpc..", "__package__.websocket..")
                .layer("Client").definedBy("__package__.api..", "__package__.dto..")
                .layer("App").definedBy("__package__.app..")
                .layer("Domain").definedBy("__package__.domain..")
                .layer("Infrastructure").definedBy("__package__.infrastructure..")
                .whereLayer("Start").mayNotBeAccessedByAnyLayer()
                .whereLayer("Adapter").mayOnlyAccessLayers("Client")
                .whereLayer("Client").mayNotAccessAnyLayer()
                .whereLayer("App").mayOnlyAccessLayers("Client", "Domain")
                .whereLayer("Domain").mayNotAccessAnyLayer()
                .whereLayer("Infrastructure").mayOnlyAccessLayers("Domain")
                .ensureAllClassesAreContainedInArchitecture()
                .check(PRODUCTION);
    }

    @Test
    void domainRunsWithoutSpringOrPersistenceFrameworks() {
        noClasses().that().resideInAPackage("__package__.domain..")
                .should().dependOnClassesThat()
                .resideInAnyPackage("org.springframework..", "jakarta.persistence..",
                        "org.apache.ibatis..", "java.sql..")
                .check(PRODUCTION);
    }

    @Test
    void queriesUseReadOnlyPorts() {
        noClasses().that().resideInAPackage("__package__.app..executor.query..")
                .should().dependOnClassesThat().haveSimpleNameEndingWith("Repository")
                .orShould().dependOnClassesThat().resideInAPackage("__package__.app..executor.command..")
                .check(PRODUCTION);
    }

    @Test
    void domainPackagesAreIndependent() {
        slices().matching("__package__.domain.(*)..")
                .should().notDependOnEachOther()
                .check(PRODUCTION);
    }
}
