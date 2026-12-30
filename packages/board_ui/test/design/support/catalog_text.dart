library;

class CatalogText {
  const CatalogText({
    required this.title,
    required this.create,
    required this.share,
    required this.duplicate,
    required this.more,
    required this.delete,
    required this.name,
    required this.untitled,
    required this.typedName,
    required this.typedSearch,
    required this.tools,
    required this.profiles,
    required this.subjects,
    required this.paper,
    required this.paperStyle,
    required this.lined,
    required this.pageSize,
    required this.snap,
    required this.deleteNotebook,
    required this.footer,
    required this.menu,
    required this.arrange,
    required this.pageDeleted,
    required this.undo,
    required this.alertTitle,
    required this.alertMessage,
    required this.sections,
  });

  static const CatalogText en = CatalogText(
    title: 'Components',
    create: 'Create notebook',
    share: 'Share',
    duplicate: 'Duplicate',
    more: 'More',
    delete: 'Delete',
    name: 'Name',
    untitled: 'Untitled notebook',
    typedName: 'Quarterly architecture review',
    typedSearch: 'Rectangle',
    tools: ['Pen', 'Marker', 'Eraser'],
    profiles: ['Board', 'Diagram', 'Sketch', 'Notebook'],
    subjects: ['All', 'Physics', 'History', 'Spanish literature'],
    paper: 'Paper',
    paperStyle: 'Paper style',
    lined: 'Lined',
    pageSize: 'Page size',
    snap: 'Snap to grid',
    deleteNotebook: 'Delete notebook',
    footer: 'Changes apply to new pages.',
    menu: [
      'Cut',
      'Copy',
      'Paste',
      'Duplicate',
      'Bring to front',
      'Lock',
      'Delete',
    ],
    arrange: ['Bring forward', 'Send backward', 'Send to back'],
    pageDeleted: 'Page deleted',
    undo: 'Undo',
    alertTitle: 'Delete this notebook?',
    alertMessage: 'Its 12 pages will be removed from this device.',
    sections: [
      'Buttons',
      'Icon buttons',
      'Fields',
      'Segmented controls',
      'Capsules',
      'Switch and slider',
      'Grouped list',
      'Menu',
      'Notice',
      'Glass',
    ],
  );

  static const CatalogText es = CatalogText(
    title: 'Componentes',
    create: 'Crear cuaderno',
    share: 'Compartir',
    duplicate: 'Duplicar',
    more: 'Más',
    delete: 'Eliminar',
    name: 'Nombre',
    untitled: 'Cuaderno sin título',
    typedName: 'Revisión trimestral de arquitectura',
    typedSearch: 'Rectángulo',
    tools: ['Pluma', 'Marcador', 'Borrador'],
    profiles: ['Pizarra', 'Diagrama', 'Boceto', 'Cuaderno'],
    subjects: ['Todo', 'Física', 'Historia', 'Literatura española'],
    paper: 'Papel',
    paperStyle: 'Estilo del papel',
    lined: 'Rayado',
    pageSize: 'Tamaño de página',
    snap: 'Ajustar a la cuadrícula',
    deleteNotebook: 'Eliminar cuaderno',
    footer: 'Los cambios se aplican a las páginas nuevas.',
    menu: [
      'Cortar',
      'Copiar',
      'Pegar',
      'Duplicar',
      'Traer al frente',
      'Bloquear',
      'Eliminar',
    ],
    arrange: ['Traer adelante', 'Enviar atrás', 'Enviar al fondo'],
    pageDeleted: 'Página eliminada',
    undo: 'Deshacer',
    alertTitle: '¿Eliminar este cuaderno?',
    alertMessage: 'Sus 12 páginas se quitarán de este dispositivo.',
    sections: [
      'Botones',
      'Botones de icono',
      'Campos',
      'Controles segmentados',
      'Cápsulas',
      'Interruptor y deslizador',
      'Lista agrupada',
      'Menú',
      'Aviso',
      'Cristal',
    ],
  );

  final String title;

  final String create, share, duplicate, more, delete;

  final String name, untitled, typedName, typedSearch;

  final List<String> tools, profiles;

  final List<String> subjects;

  final String paper, paperStyle, lined, pageSize, snap, deleteNotebook;

  final String footer;

  final List<String> menu;

  final List<String> arrange;

  final String pageDeleted, undo;

  final String alertTitle, alertMessage;

  final List<String> sections;
}
