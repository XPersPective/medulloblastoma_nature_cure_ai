/**
 * C001: Cycle Detection using DFS
 * @param {Object} data - The parsed JSON artifact
 * @returns {Array<string>} List of errors
 */
function validate(data) {
  const errors = [];
  if (data.dependency_graph && data.dependency_graph.edges) {
    const edges = data.dependency_graph.edges;
    const nodes = data.dependency_graph.nodes || [];

    // Build adjacency list
    const adj = {};
    nodes.forEach((n) => (adj[n.id] = []));
    edges.forEach((e) => {
      if (!adj[e.from]) adj[e.from] = [];
      adj[e.from].push(e.to);
    });

    // Cycle detection using DFS
    const visited = {};
    const recStack = {};

    function isCyclic(node) {
      if (!visited[node]) {
        visited[node] = true;
        recStack[node] = true;

        const neighbors = adj[node] || [];
        for (let i = 0; i < neighbors.length; i++) {
          const nextNode = neighbors[i];
          if (!visited[nextNode] && isCyclic(nextNode)) {
            return true;
          } else if (recStack[nextNode]) {
            return true;
          }
        }
      }
      recStack[node] = false;
      return false;
    }

    for (const node of Object.keys(adj)) {
      if (isCyclic(node)) {
        errors.push(`C001: Cycle detected in dependency graph starting at node ${node}`);
        break;
      }
    }
  }
  return errors;
}

module.exports = { validate };
