/*
QUESTÃO 02

Trigger: dbo.trigger_prevent_assignment_teaches

Objetivo:
Impedir que um instrutor receba uma nova aula
caso ele já tenha 2 ou mais atribuições no mesmo ano.
*/

CREATE OR ALTER TRIGGER dbo.trigger_prevent_assignment_teaches
ON dbo.teaches
AFTER INSERT
AS
BEGIN

    /*
    A tabela "inserted" é uma tabela temporária do SQL Server.

    Ela guarda os dados que acabaram de ser inseridos
    na tabela dbo.teaches.
    */

    IF EXISTS (
        SELECT 1
        FROM inserted i
        WHERE (
            /*
            Conta quantas atribuições o instrutor possui
            no mesmo ano.
            */
            SELECT COUNT(*)
            FROM dbo.teaches t
            WHERE t.ID = i.ID
              AND t.year = i.year
        ) > 2
    )

    BEGIN

        /*
        Se a quantidade for maior que 2,
        significa que o instrutor já ultrapassou
        o limite permitido.
        */

        ROLLBACK TRANSACTION;

        /*
        Mostra uma mensagem de erro para o usuário.
        */

        RAISERROR (
            'Erro: o instrutor já possui 2 atribuições neste ano.',
            16,
            1
        );

    END

END;


/*
Consulta para descobrir instrutores que já possuem
2 ou mais atribuições no mesmo ano.
*/

SELECT 
    ID,
    year,
    COUNT(*) AS quantidade_atribuicoes
FROM dbo.teaches
GROUP BY ID, year
HAVING COUNT(*) >= 2;

/*
Teste  da trigger.
*/

SELECT TOP 10
    course_id,
    sec_id,
    semester,
    year
FROM dbo.section
WHERE year = 2003;


INSERT INTO dbo.teaches (ID, course_id, sec_id, semester, year)
VALUES (99052, '319', '1', 'Spring', 2003);