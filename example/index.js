module.exports = async function (context, req) {
    context.log('JavaScript HTTP trigger function processed a request.');

    const name = (req.query.name || (req.body && req.body.name));
    
    if (name) {
        context.res = {
            status: 200,
            headers: {
                'Content-Type': 'application/json'
            },
            body: {
                message: `¡Hola ${name}! Bienvenido a Azure Functions con Terraform`,
                timestamp: new Date().toISOString(),
                function: 'azfunction-terraform-lab',
                status: 'success'
            }
        };
    } else {
        context.res = {
            status: 400,
            headers: {
                'Content-Type': 'application/json'
            },
            body: {
                message: "Por favor, proporciona un parámetro 'name' en la query string o en el body de la petición",
                example: "?name=TuNombre",
                status: 'error'
            }
        };
    }
}