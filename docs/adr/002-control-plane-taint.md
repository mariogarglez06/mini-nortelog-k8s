# ADR 002 — Separación de cargas de trabajo del Control Plane

## Estado

Aceptado. Validación automatizada pendiente.

## Contexto

K3s permite por defecto ejecutar aplicaciones en el nodo Control Plane, además de en los nodos Worker.

## Decisión

Aplicar el Taint `dedicated=control-plane:NoSchedule` al nodo servidor mediante la configuración declarativa de k3d.

Las aplicaciones de NorteLog no dispondrán de una Toleration para dicha restricción.

## Justificación

- Separar las cargas de trabajo de las tareas de administración.
- Reducir la competencia por recursos del Control Plane.
- Mantener una infraestructura reproducible.
- Demostrar conocimientos de scheduling en Kubernetes.

## Validación

Se ha comprobado experimentalmente que un Pod sin la Toleration correspondiente permanece en estado Pending, mientras que un Pod con dicha Toleration puede ejecutarse en el servidor.

Se incorpora una comprobación automatizada mediante GitHub Actions.

## Consecuencias

- Las aplicaciones ordinarias se ejecutarán en los Workers.
- Los componentes autorizados podrán tolerar la restricción.
- Se reduce la capacidad disponible para las aplicaciones al reservar el servidor.
- La medida no constituye un mecanismo de aislamiento de seguridad por sí sola.
